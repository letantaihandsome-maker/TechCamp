package com.techcamp.controller;

import com.techcamp.service.OtpService;
import com.techcamp.service.EmailService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/verify-otp")
public class VerifyOtpServlet extends HttpServlet {

    private final OtpService otpService =
            new OtpService();

    private final EmailService emailService =
            new EmailService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("pendingEmail") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/register"
            );
            return;
        }

        request.setAttribute(
                "notice", session.getAttribute("otpNotice")
        );

        session.removeAttribute("otpNotice");

        request.getRequestDispatcher(
                "/WEB-INF/views/auth/verify-otp.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("csrfToken") == null
                || !session.getAttribute("csrfToken").equals(
                request.getParameter("csrfToken"))) {

            response.sendError(403);
            return;
        }

        String email = (String)
                session.getAttribute("pendingEmail");

        if (email == null) {
            response.sendRedirect(
                    request.getContextPath() + "/register"
            );
            return;
        }

        // Gửi lại OTP
        if ("resend".equals(request.getParameter("action"))) {

            try {

                String otp = otpService.createOtp(email);
                emailService.sendOtp(email, otp);

                session.setAttribute(
                        "otpNotice", "Đã gửi lại mã OTP!"
                );

            } catch (Exception e) {
                session.setAttribute(
                        "otpNotice",
                        "Chưa thể gửi lại OTP. Vui lòng chờ và thử lại."
                );
            }

            response.sendRedirect(
                    request.getContextPath() + "/verify-otp"
            );
            return;
        }

        // Xác thực OTP
        String otp = request.getParameter("otp");

        try {

            if (otpService.verifyOtp(email, otp)) {

                session.removeAttribute("pendingEmail");

                response.sendRedirect(
                        request.getContextPath() + "/login"
                );
                return;
            }

            request.setAttribute(
                    "error", "OTP không hợp lệ hoặc đã hết hạn!"
            );

        } catch (Exception e) {

            request.setAttribute(
                    "error", "Không thể xác thực OTP!"
            );
        }

        doGet(request, response);
    }
}