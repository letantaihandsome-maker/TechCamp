package com.techcamp.dao;

import com.techcamp.util.DBConnection;
import java.sql.*;

public class OtpDAO {

    public void saveOtp(String email, String otpHash)
            throws SQLException {

        String sql = "CALL api.sp_luu_otp_email(?, ?)";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setString(1, email);
            ps.setString(2, otpHash);
            ps.execute();
        }
    }

    public boolean verifyOtp(String email, String otpHash)
            throws SQLException {

        String sql =
                "SELECT api.fn_xac_thuc_email_otp(?, ?)";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setString(1, email);
            ps.setString(2, otpHash);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next() && rs.getBoolean(1);
            }
        }
    }
}