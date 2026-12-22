package com.techcamp.controller;

import com.techcamp.service.AuthService;
import com.techcamp.service.EmailService;
import com.techcamp.service.OtpService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.Locale;
import java.util.UUID;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final AuthService authService =
            new AuthService();

    private final OtpService otpService =
            new OtpService();

    private final EmailService emailService =
            new EmailService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        if (session.getAttribute("csrfToken") == null) {
            session.setAttribute(
                    "csrfToken",
                    UUID.randomUUID().toString()
            );
        }

        request.getRequestDispatcher(
                "/WEB-INF/views/auth/register.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("csrfToken") == null
                || !session.getAttribute("csrfToken").equals(
                request.getParameter("csrfToken"))) {

            response.sendError(403);
            return;
        }

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword =
                request.getParameter("confirmPassword");
        String hoTen = request.getParameter("hoTen");
        String soDienThoai =
                request.getParameter("soDienThoai");

        if (email == null || email.length() > 255
                || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")) {
            request.setAttribute("error", "Email không hợp lệ!");
            doGet(request, response);
            return;
        }

        email = email.trim().toLowerCase(Locale.ROOT);

        // Đăng ký tài khoản
        try {

            authService.register(
                    email,
                    password,
                    confirmPassword,
                    hoTen,
                    soDienThoai
            );

        } catch (Exception e) {

            request.setAttribute(
                    "error",
                    "Không thể đăng ký. Vui lòng kiểm tra thông tin."
            );

            doGet(request, response);
            return;
        }

        session.setAttribute("pendingEmail", email);

        // Tạo và gửi OTP
        try {

            String otp = otpService.createOtp(email);

            emailService.sendOtp(email, otp);

        } catch (Exception e) {

            session.setAttribute(
                    "otpNotice",
                    "Chưa gửi được OTP. Vui lòng thử gửi lại."
            );
        }

        response.sendRedirect(
                request.getContextPath() + "/verify-otp"
        );
    }
}