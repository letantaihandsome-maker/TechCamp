package com.techcamp.service;

import com.techcamp.dao.MauSanPhamDAO;
import com.techcamp.model.MauSanPham;
import com.techcamp.model.MauSanPhamChiTiet;
import java.util.Optional;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

public class MauSanPhamService {

    private final MauSanPhamDAO dao =
            new MauSanPhamDAO();

    public List<MauSanPham> getAll()
            throws SQLException {

        return dao.findAll();
    }

    public List<MauSanPham> search(
            String tuKhoa,
            Long danhMucId,
            BigDecimal giaMin,
            BigDecimal giaMax)
            throws SQLException {

        if (giaMin != null && giaMin.signum() < 0) {
            throw new IllegalArgumentException(
                    "Giá tối thiểu không hợp lệ!");
        }

        if (giaMax != null && giaMax.signum() < 0) {
            throw new IllegalArgumentException(
                    "Giá tối đa không hợp lệ!");
        }

        if (giaMin != null && giaMax != null
                && giaMin.compareTo(giaMax) > 0) {

            throw new IllegalArgumentException(
                    "Giá tối thiểu không được lớn hơn giá tối đa!");
        }

        return dao.search(
                tuKhoa, danhMucId, giaMin, giaMax
        );
    }

    public Optional<MauSanPhamChiTiet> getBySlug(
            String slug) throws SQLException {

        if (slug == null || slug.isBlank()
                || slug.length() > 220) {

            return Optional.empty();
        }

        return dao.findBySlug(slug);
    }
}