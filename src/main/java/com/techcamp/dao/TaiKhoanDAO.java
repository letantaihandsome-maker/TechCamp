
package com.techcamp.dao;

import com.techcamp.model.*;
import com.techcamp.util.DBConnection;

import java.sql.*;
import java.time.OffsetDateTime;
import java.util.Optional;

public class TaiKhoanDAO {

    public record ThongTinDangNhap(
            TaiKhoan taiKhoan,
            String matKhauHash,
            boolean emailDaXacThuc,
            OffsetDateTime khoaDen
    ) {
        @Override
        public String toString() {
            return "ThongTinDangNhap[protected]";
        }
    }

    public Optional<ThongTinDangNhap> findByEmail(
            String email) throws SQLException {

        String sql = """
            SELECT *
            FROM api.fn_lay_tai_khoan_theo_email(?)
            """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    TaiKhoan tk = TaiKhoanFactory.create(
                            rs.getLong("id"),
                            rs.getString("email"),
                            rs.getString("ho_ten"),
                            rs.getString("trang_thai"),
                            LoaiTaiKhoan.valueOf(
                                    rs.getString("loai_tai_khoan")
                            )
                    );

                    return Optional.of(
                            new ThongTinDangNhap(
                                    tk,
                                    rs.getString("mat_khau_hash"),
                                    rs.getBoolean("email_da_xac_thuc"),
                                    rs.getObject(
                                            "khoa_den",
                                            OffsetDateTime.class
                                    )
                            )
                    );
                }
            }
        }

        return Optional.empty();
    }

    public void register(
            String email,
            String passwordHash,
            String hoTen,
            String soDienThoai
    ) throws SQLException {

        String sql = "CALL api.sp_dang_ky(?, ?, ?, ?)";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setString(1, email);
            ps.setString(2, passwordHash);
            ps.setString(3, hoTen);
            ps.setString(4, soDienThoai);

            ps.execute();
        }
    }
}
