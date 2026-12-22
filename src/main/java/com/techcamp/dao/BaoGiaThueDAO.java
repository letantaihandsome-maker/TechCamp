package com.techcamp.dao;

import com.techcamp.model.BaoGiaThue;
import com.techcamp.util.DBConnection;

import java.sql.*;
import java.time.OffsetDateTime;
import java.util.Optional;

public class BaoGiaThueDAO {

    public Optional<BaoGiaThue> getBaoGia(
            long mauId,
            OffsetDateTime nhan,
            OffsetDateTime tra,
            int soLuong)
            throws SQLException {

        String sql =
                "SELECT * FROM api.fn_bao_gia_thue(?, ?, ?, ?)";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setLong(1, mauId);
            ps.setObject(2, nhan);
            ps.setObject(3, tra);
            ps.setInt(4, soLuong);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    BaoGiaThue baoGia = new BaoGiaThue(
                            rs.getInt("so_ngay_thue"),
                            rs.getLong("so_thiet_bi_trong"),
                            rs.getBigDecimal("tien_thue"),
                            rs.getBigDecimal("tien_coc"),
                            rs.getBigDecimal("tong_du_kien")
                    );

                    return Optional.of(baoGia);
                }
            }
        }

        return Optional.empty();
    }
}