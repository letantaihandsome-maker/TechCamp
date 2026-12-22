package com.techcamp.dao;

import com.techcamp.model.DanhMuc;
import com.techcamp.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DanhMucDAO {

    public List<DanhMuc> findAll()
            throws SQLException {

        List<DanhMuc> danhSach = new ArrayList<>();

        String sql =
                "SELECT * FROM api.fn_lay_danh_muc()";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()
        ) {

            while (rs.next()) {

                DanhMuc dm = new DanhMuc(
                        rs.getLong("id"),
                        rs.getString("ten_vi"),
                        rs.getString("ten_en"),
                        rs.getString("slug_vi"),
                        rs.getString("slug_en"),
                        rs.getObject("thu_tu", Integer.class)
                );

                danhSach.add(dm);
            }
        }

        return danhSach;
    }
}