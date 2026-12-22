package com.techcamp.controller;

import com.techcamp.service.DanhMucService;
import com.techcamp.service.MauSanPhamService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet(urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {

    private final DanhMucService danhMucService =
            new DanhMucService();

    private final MauSanPhamService mauSanPhamService =
            new MauSanPhamService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String tuKhoa = request.getParameter("tuKhoa");
        String dm = request.getParameter("danhMucId");
        String min = request.getParameter("giaMin");
        String max = request.getParameter("giaMax");

        request.setAttribute("tuKhoa", tuKhoa);
        request.setAttribute("giaMin", min);
        request.setAttribute("giaMax", max);

        try {

            request.setAttribute(
                    "danhSachDanhMuc",
                    danhMucService.getAll()
            );

            try {

                Long danhMucId =
                        dm == null || dm.isBlank()
                                ? null : Long.valueOf(dm);

                if (danhMucId != null && danhMucId <= 0) {
                    throw new IllegalArgumentException(
                            "Danh mục không hợp lệ!");
                }

                BigDecimal giaMin = parseGia(min);
                BigDecimal giaMax = parseGia(max);

                request.setAttribute(
                        "danhMucId", danhMucId
                );

                request.setAttribute(
                        "danhSachSanPham",
                        mauSanPhamService.search(
                                tuKhoa,
                                danhMucId,
                                giaMin,
                                giaMax
                        )
                );

            } catch (IllegalArgumentException e) {

                request.setAttribute(
                        "error", "Điều kiện tìm kiếm không hợp lệ!"
                );

                request.setAttribute(
                        "danhSachSanPham", List.of()
                );
            }

            request.setAttribute("title", "TechCamp");

            request.getRequestDispatcher(
                    "/WEB-INF/views/customer/home.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                    "Không thể tải sản phẩm", e
            );
        }
    }

    private BigDecimal parseGia(String gia) {

        if (gia == null || gia.isBlank()) {
            return null;
        }

        if (!gia.matches("[0-9]{1,14}")) {
            throw new IllegalArgumentException(
                    "Giá không hợp lệ!");
        }

        return new BigDecimal(gia);
    }
}