package com.techcamp.controller;

import com.techcamp.model.TaiKhoan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet(urlPatterns = {
        "/dashboard",
        "/employee/dashboard",
        "/owner/dashboard",
        "/admin/dashboard"
})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        TaiKhoan tk = (TaiKhoan) request
                .getSession(false)
                .getAttribute("taiKhoan");

        String context = request.getContextPath();

        response.setHeader("Cache-Control", "no-store");

        if ("/dashboard".equals(request.getServletPath())) {

            String url = switch (tk.getLoaiTaiKhoan()) {

                case KHACH_HANG -> "/home";

                case NHAN_VIEN -> "/employee/dashboard";

                case CHU_CUA_HANG -> "/owner/dashboard";

                case ADMIN -> "/admin/dashboard";
            };

            response.sendRedirect(context + url);
            return;
        }

        request.getRequestDispatcher(
                "/WEB-INF/views/common/dashboard.jsp"
        ).forward(request, response);
    }
}
