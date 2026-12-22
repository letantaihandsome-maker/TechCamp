package com.techcamp.controller;

import com.techcamp.model.GioHangItem;
import com.techcamp.service.BaoGiaThueService;
import com.techcamp.service.MauSanPhamService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

@WebServlet("/cart")
public class GioHangServlet extends HttpServlet {

    private final MauSanPhamService sanPhamService =
            new MauSanPhamService();

    private final BaoGiaThueService baoGiaService =
            new BaoGiaThueService();

    // Lấy giỏ hàng từ Session
    @SuppressWarnings("unchecked")
    private Map<Long, GioHangItem> getCart(
            HttpSession session) {

        Map<Long, GioHangItem> cart =
                (Map<Long, GioHangItem>)
                        session.getAttribute("gioHang");

        if (cart == null) {

            cart = new LinkedHashMap<>();

            session.setAttribute("gioHang", cart);
        }

        return cart;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession();

        List<GioHangItem> items;

        synchronized (session) {

            if (session.getAttribute("csrfToken") == null) {

                session.setAttribute(
                        "csrfToken",
                        UUID.randomUUID().toString()
                );
            }

            items = new ArrayList<>(
                    getCart(session).values()
            );

            request.setAttribute(
                    "message",
                    session.getAttribute("cartMessage")
            );

            session.removeAttribute("cartMessage");
        }

        BigDecimal tongTienThue = BigDecimal.ZERO;
        BigDecimal tongTienCoc = BigDecimal.ZERO;

        for (GioHangItem item : items) {

            tongTienThue = tongTienThue.add(
                    item.getTienThue()
            );

            tongTienCoc = tongTienCoc.add(
                    item.getTienCoc()
            );
        }

        request.setAttribute("items", items);

        request.setAttribute(
                "tongTienThue", tongTienThue
        );

        request.setAttribute(
                "tongTienCoc", tongTienCoc
        );

        request.setAttribute(
                "tongThanhToan",
                tongTienThue.add(tongTienCoc)
        );

        request.getRequestDispatcher(
                "/WEB-INF/views/customer/cart.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("csrfToken") == null
                || !session.getAttribute("csrfToken").equals(
                request.getParameter("csrfToken"))) {

            response.sendError(403);
            return;
        }

        String action = request.getParameter("action");

        synchronized (session) {

            Map<Long, GioHangItem> cart = getCart(session);

            try {

                if ("add".equals(action)) {

                    addToCart(request, cart);

                    session.setAttribute(
                            "cartMessage",
                            "Thêm vào giỏ hàng thành công!"
                    );

                } else if ("remove".equals(action)) {

                    long id = Long.parseLong(
                            request.getParameter("id")
                    );

                    cart.remove(id);

                } else if ("clear".equals(action)) {

                    cart.clear();

                } else {

                    response.sendError(400);
                    return;
                }

                session.setAttribute("gioHang", cart);

            } catch (Exception e) {

                session.setAttribute(
                        "cartMessage",
                        "Không thể cập nhật giỏ hàng. "
                                + "Hãy kiểm tra thời gian và số lượng."
                );
            }
        }

        response.sendRedirect(
                request.getContextPath() + "/cart"
        );
    }

    // Thêm sản phẩm vào giỏ hàng
    private void addToCart(
            HttpServletRequest request,
            Map<Long, GioHangItem> cart)
            throws Exception {

        String slug = request.getParameter("slug");

        String nhan = LocalDateTime.parse(
                request.getParameter("nhan")
        ).toString();

        String tra = LocalDateTime.parse(
                request.getParameter("tra")
        ).toString();

        int soLuong = Integer.parseInt(
                request.getParameter("soLuong")
        );

        if (soLuong < 1 || soLuong > 100) {
            throw new IllegalArgumentException();
        }

        // Các sản phẩm phải cùng thời gian thuê
        for (GioHangItem item : cart.values()) {

            if (!item.getThoiGianNhan().equals(nhan)
                    || !item.getThoiGianTra().equals(tra)) {

                throw new IllegalArgumentException(
                        "Không cùng thời gian thuê"
                );
            }
        }

        var chiTiet = sanPhamService.getBySlug(slug)
                .orElseThrow();

        var sp = chiTiet.getSanPham();

        // Nếu đã có sản phẩm thì cộng số lượng
        GioHangItem itemCu = cart.get(sp.getId());

        if (itemCu != null) {
            soLuong = Math.addExact(
                    soLuong, itemCu.getSoLuong()
            );
        }

        // Tính lại báo giá từ database
        var baoGia = baoGiaService.tinhBaoGia(
                sp.getId(),
                nhan,
                tra,
                soLuong
        ).orElseThrow();

        // Kiểm tra số lượng thiết bị trống
        if (baoGia.getSoThietBiTrong() < soLuong) {

            throw new IllegalArgumentException(
                    "Không đủ thiết bị"
            );
        }

        GioHangItem itemMoi = new GioHangItem(
                sp.getId(),
                sp.getTenVi(),
                nhan,
                tra,
                soLuong,
                baoGia.getTienThue(),
                baoGia.getTienCoc()
        );

        cart.put(sp.getId(), itemMoi);
    }
}