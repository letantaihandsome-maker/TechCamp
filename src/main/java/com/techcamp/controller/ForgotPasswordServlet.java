package com.techcamp.controller;

import com.techcamp.service.PasswordResetService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.Locale;
import java.util.UUID;

@WebServlet(urlPatterns = {
        "/forgot-password",
        "/verify-reset-otp"
})
public class ForgotPasswordServlet extends HttpServlet {

    private final PasswordResetService service =
            new PasswordResetService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession();

        if (session.getAttribute("csrfToken") == null) {

            session.setAttribute(
                    "csrfToken",
                    UUID.randomUUID().toString()
            );
        }

        String path = request.getServletPath();

        if ("/verify-reset-otp".equals(path)) {

            if (session.getAttribute("resetEmail") == null) {

                response.sendRedirect(
                        request.getContextPath()
                                + "/forgot-password"
                );
                return;
            }

            request.getRequestDispatcher(
                    "/WEB-INF/views/auth/verify-reset-otp.jsp"
            ).forward(request, response);

        } else {

            request.getRequestDispatcher(
                    "/WEB-INF/views/auth/forgot-password.jsp"
            ).forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        // Kiểm tra CSRF
        if (session == null
                || session.getAttribute("csrfToken") == null
                || !session.getAttribute("csrfToken").equals(
                request.getParameter("csrfToken"))) {

            response.sendError(403);
            return;
        }

        String path = request.getServletPath();

        // Bước 1: Yêu cầu gửi OTP
        if ("/forgot-password".equals(path)) {

            String email = request.getParameter("email");

            if (email == null
                    || email.length() > 255
                    || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")) {

                request.setAttribute(
                        "error", "Email không hợp lệ!"
                );

                doGet(request, response);
                return;
            }

            email = email.trim().toLowerCase(Locale.ROOT);

            session.removeAttribute("resetToken");
            session.setAttribute("resetEmail", email);

            try {
                service.requestOtp(email);

            } catch (Exception e) {
                log("Loi gui OTP: "
                        + e.getClass().getSimpleName());
            }

            response.sendRedirect(
                    request.getContextPath()
                            + "/verify-reset-otp"
            );

            return;
        }

        // Bước 2: Xác thực OTP
        String email = (String)
                session.getAttribute("resetEmail");

        if (email == null) {

            response.sendRedirect(
                    request.getContextPath()
                            + "/forgot-password"
            );
            return;
        }

        // Gửi lại OTP
        if ("resend".equals(
                request.getParameter("action"))) {

            session.removeAttribute("resetToken");

            try {
                service.requestOtp(email);

            } catch (Exception e) {
                log("Loi gui lai OTP: "
                        + e.getClass().getSimpleName());
            }

            response.sendRedirect(
                    request.getContextPath()
                            + "/verify-reset-otp"
            );

            return;
        }

        String otp = request.getParameter("otp");

        try {

            var result = service.verifyOtp(email, otp);

            if (result.isPresent()) {

                session.setAttribute(
                        "resetToken",
                        result.get()
                );

                response.sendRedirect(
                        request.getContextPath()
                                + "/reset-password"
                );

                return;
            }

            request.setAttribute(
                    "error",
                    "OTP không hợp lệ hoặc đã hết hạn!"
            );

        } catch (Exception e) {

            request.setAttribute(
                    "error", "Không thể xác thực OTP!"
            );
        }

        doGet(request, response);
    }
}