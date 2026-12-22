package com.techcamp.dao;

import com.techcamp.util.DBConnection;

import java.sql.*;

public class PasswordResetDAO {

    // Lưu OTP quên mật khẩu
    public boolean saveOtp(String email, String otpHash)
            throws SQLException {

        return executeBoolean(
                "SELECT api.fn_luu_otp_reset(?, ?)",
                email, otpHash
        );
    }

    // Xác thực OTP
    public boolean verifyOtp(String email,
                             String otpHash,
                             String resetTokenHash)
            throws SQLException {

        return executeBoolean(
                "SELECT api.fn_xac_thuc_otp_reset(?, ?, ?)",
                email, otpHash, resetTokenHash
        );
    }

    // Đặt lại mật khẩu
    public boolean resetPassword(String email,
                                 String resetTokenHash,
                                 String passwordHash)
            throws SQLException {

        return executeBoolean(
                "SELECT api.fn_dat_lai_mat_khau(?, ?, ?)",
                email, resetTokenHash, passwordHash
        );
    }

    // Hàm dùng chung để gọi PostgreSQL
    private boolean executeBoolean(String sql,
                                   String... params)
            throws SQLException {

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            for (int i = 0; i < params.length; i++) {
                ps.setString(i + 1, params[i]);
            }

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getBoolean(1);
            }
        }
    }
}