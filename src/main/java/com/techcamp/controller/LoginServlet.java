package com.techcamp.controller;

import com.techcamp.model.LoaiTaiKhoan;
import com.techcamp.service.AuthService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet(urlPatterns = {
        "/login",
        "/internal/login"
})
public class LoginServlet extends HttpServlet {

    private final AuthService authService =
            new AuthService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        if (session.getAttribute("taiKhoan") != null) {
            response.sendRedirect(
                    request.getContextPath() + "/dashboard"
            );
            return;
        }

        if (session.getAttribute("csrfToken") == null) {
            session.setAttribute(
                    "csrfToken",
                    UUID.randomUUID().toString()
            );
        }

        request.setAttribute(
                "loginPath",
                request.getServletPath()
        );

        request.getRequestDispatcher(
                "/WEB-INF/views/auth/login.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Kiểm tra CSRF
        if (session == null
                || session.getAttribute("csrfToken") == null
                || !session.getAttribute("csrfToken").equals(
                request.getParameter("csrfToken"))) {

            response.sendError(403);
            return;
        }

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {

            var result = authService.login(email, password);

            boolean laNoiBo = "/internal/login".equals(
                    request.getServletPath()
            );

            // Kiểm tra đúng cổng đăng nhập
            boolean hopLe = result.isPresent()
                    && (laNoiBo
                    ? result.get().getLoaiTaiKhoan()
                    != LoaiTaiKhoan.KHACH_HANG
                    : result.get().getLoaiTaiKhoan()
                    == LoaiTaiKhoan.KHACH_HANG);

            if (hopLe) {

                // Đổi Session ID
                request.changeSessionId();

                // Lưu tài khoản vào Session
                session.setAttribute(
                        "taiKhoan",
                        result.get()
                );

                session.setAttribute(
                        "csrfToken",
                        UUID.randomUUID().toString()
                );

                session.removeAttribute("pendingEmail");

                // Chuyển đến DashboardServlet
                response.sendRedirect(
                        request.getContextPath() + "/dashboard"
                );

                return;
            }

            request.setAttribute(
                    "error",
                    "Email hoặc mật khẩu không hợp lệ!"
            );

            doGet(request, response);

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}