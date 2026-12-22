package com.techcamp.dao;

import com.techcamp.model.MauSanPham;
import com.techcamp.model.MauSanPhamChiTiet;
import com.techcamp.util.DBConnection;

import java.sql.*;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class MauSanPhamDAO {

    // 1. Lấy toàn bộ sản phẩm
    public List<MauSanPham> findAll()
            throws SQLException {

        return search(null, null, null, null);
    }

    // 2. Tìm kiếm và lọc sản phẩm
    public List<MauSanPham> search(
            String tuKhoa,
            Long danhMucId,
            BigDecimal giaMin,
            BigDecimal giaMax)
            throws SQLException {

        List<MauSanPham> danhSach = new ArrayList<>();

        String sql =
                "SELECT * FROM api.fn_tim_kiem_san_pham(?, ?, ?, ?)";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, tuKhoa);

            if (danhMucId == null) {
                ps.setNull(2, Types.BIGINT);
            } else {
                ps.setLong(2, danhMucId);
            }

            if (giaMin == null) {
                ps.setNull(3, Types.NUMERIC);
            } else {
                ps.setBigDecimal(3, giaMin);
            }

            if (giaMax == null) {
                ps.setNull(4, Types.NUMERIC);
            } else {
                ps.setBigDecimal(4, giaMax);
            }

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    danhSach.add(mapMauSanPham(rs));
                }
            }
        }

        return danhSach;
    }

    // 3. Lấy chi tiết sản phẩm theo slug
    public Optional<MauSanPhamChiTiet> findBySlug(
            String slug) throws SQLException {

        String sql =
                "SELECT * FROM api.fn_chi_tiet_san_pham(?)";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, slug);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    MauSanPham sp = mapMauSanPham(rs);

                    MauSanPhamChiTiet chiTiet =
                            new MauSanPhamChiTiet(
                                    sp,
                                    rs.getString("mo_ta_vi"),
                                    rs.getString("thong_so"),
                                    rs.getLong("tong_thiet_bi"),
                                    rs.getLong("so_thiet_bi_san_sang")
                            );

                    return Optional.of(chiTiet);
                }
            }
        }

        return Optional.empty();
    }

    // 4. Chuyển ResultSet thành đối tượng MauSanPham
    private MauSanPham mapMauSanPham(ResultSet rs)
            throws SQLException {

        return new MauSanPham(
                rs.getLong("id"),
                rs.getLong("danh_muc_id"),
                rs.getString("ten_vi"),
                rs.getString("ten_danh_muc"),
                rs.getString("slug_vi"),
                rs.getBigDecimal("don_gia_ngay"),
                rs.getBigDecimal("don_gia_tuan"),
                rs.getBigDecimal("tien_coc")
        );
    }
}