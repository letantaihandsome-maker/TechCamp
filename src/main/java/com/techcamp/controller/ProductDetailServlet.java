package com.techcamp.controller;

import com.techcamp.service.MauSanPhamService;
import com.techcamp.service.BaoGiaThueService;


import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.time.DateTimeException;
import java.util.UUID;

@WebServlet("/product")
public class ProductDetailServlet extends HttpServlet {

    private final MauSanPhamService service =
            new MauSanPhamService();

    private final BaoGiaThueService baoGiaService =
            new BaoGiaThueService();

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

        String slug = request.getParameter("slug");

        String nhan = request.getParameter("nhan");
        String tra = request.getParameter("tra");
        String soLuong = request.getParameter("soLuong");

        try {

            // Lấy chi tiết sản phẩm
            var result = service.getBySlug(slug);

            if (result.isEmpty()) {

                response.sendError(
                        404, "Không tìm thấy sản phẩm!"
                );
                return;
            }

            var chiTiet = result.get();

            request.setAttribute("chiTiet", chiTiet);

            // Giữ lại dữ liệu trên form
            request.setAttribute("nhan", nhan);
            request.setAttribute("tra", tra);

            request.setAttribute(
                    "soLuong",
                    soLuong == null ? "1" : soLuong
            );

            // Kiểm tra người dùng đã yêu cầu báo giá chưa
            if (nhan != null || tra != null || soLuong != null) {

                try {

                    if (nhan == null || nhan.isBlank()
                            || tra == null || tra.isBlank()
                            || soLuong == null || soLuong.isBlank()) {

                        throw new IllegalArgumentException();
                    }

                    int soLuongThue =
                            Integer.parseInt(soLuong);

                    // Tính báo giá
                    var baoGia = baoGiaService.tinhBaoGia(
                            chiTiet.getSanPham().getId(),
                            nhan,
                            tra,
                            soLuongThue
                    );

                    if (baoGia.isPresent()) {

                        request.setAttribute(
                                "baoGia", baoGia.get()
                        );

                        request.setAttribute(
                                "duThietBi",
                                baoGia.get().getSoThietBiTrong()
                                        >= soLuongThue
                        );

                    } else {

                        request.setAttribute(
                                "error",
                                "Không thể tính báo giá!"
                        );
                    }

                } catch (IllegalArgumentException
                         | DateTimeException e) {

                    request.setAttribute(
                            "error",
                            "Vui lòng kiểm tra ngày thuê, "
                                    + "ngày trả và số lượng!"
                    );
                }
            }

            // Chuyển dữ liệu sang JSP
            request.getRequestDispatcher(
                    "/WEB-INF/views/customer/product-detail.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                    "Không thể tải dữ liệu sản phẩm", e
            );
        }
    }
}