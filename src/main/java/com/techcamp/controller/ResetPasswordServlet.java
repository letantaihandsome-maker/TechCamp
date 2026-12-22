package com.techcamp.controller;

import com.techcamp.service.PasswordResetService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {

    private final PasswordResetService service =
            new PasswordResetService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("resetEmail") == null
                || session.getAttribute("resetToken") == null) {

            response.sendRedirect(
                    request.getContextPath()
                            + "/forgot-password"
            );
            return;
        }

        request.getRequestDispatcher(
                "/WEB-INF/views/auth/reset-password.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("csrfToken") == null
                || !session.getAttribute("csrfToken").equals(
                request.getParameter("csrfToken"))) {

            response.sendError(403);
            return;
        }

        String email = (String)
                session.getAttribute("resetEmail");

        String token = (String)
                session.getAttribute("resetToken");

        String password = request.getParameter("password");

        String confirmPassword =
                request.getParameter("confirmPassword");

        try {

            boolean result = service.resetPassword(
                    email, token, password, confirmPassword
            );

            if (result) {

                session.invalidate();

                response.sendRedirect(
                        request.getContextPath() + "/login"
                );

                return;
            }

            request.setAttribute(
                    "error",
                    "Quyền đặt lại mật khẩu không còn hợp lệ!"
            );

        } catch (IllegalArgumentException e) {

            request.setAttribute("error", e.getMessage());

        } catch (Exception e) {

            request.setAttribute(
                    "error", "Không thể đặt lại mật khẩu!"
            );
        }

        doGet(request, response);
    }
}
