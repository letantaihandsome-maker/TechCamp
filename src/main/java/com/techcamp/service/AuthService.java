
package com.techcamp.service;

import com.techcamp.dao.TaiKhoanDAO;
import com.techcamp.model.TaiKhoan;

import org.mindrot.jbcrypt.BCrypt;

import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.Locale;
import java.util.Optional;

public class AuthService {

    private final TaiKhoanDAO taiKhoanDAO =
            new TaiKhoanDAO();

    public Optional<TaiKhoan> login(
            String email,
            String password
    ) throws SQLException {

        if (email == null || email.isBlank()
                || password == null
                || password.isEmpty()) {

            return Optional.empty();
        }

        if (password.getBytes(
                StandardCharsets.UTF_8).length > 72
                || password.indexOf('\0') >= 0) {

            return Optional.empty();
        }

        email = email.trim().toLowerCase(Locale.ROOT);

        var result = taiKhoanDAO.findByEmail(email);

        // Không tìm thấy tài khoản
        if (result.isEmpty()) {
            return Optional.empty();
        }

        var thongTin = result.get();
        TaiKhoan tk = thongTin.taiKhoan();

        // Kiểm tra trạng thái hoạt động
        if (!tk.isHoatDong()) {
            return Optional.empty();
        }

        // Kiểm tra xác thực email
        if (!thongTin.emailDaXacThuc()) {
            return Optional.empty();
        }

        // Kiểm tra khóa đăng nhập tạm thời
        if (thongTin.khoaDen() != null
                && thongTin.khoaDen().isAfter(
                OffsetDateTime.now())) {

            return Optional.empty();
        }

        // Kiểm tra mật khẩu
        if (!BCrypt.checkpw(
                password,
                thongTin.matKhauHash())) {

            return Optional.empty();
        }

        // Đăng nhập thành công
        return Optional.of(tk);
    }

    public void register(
            String email,
            String password,
            String confirmPassword,
            String hoTen,
            String soDienThoai
    ) throws SQLException {

        if (email == null || email.isBlank()
                || hoTen == null || hoTen.isBlank()) {

            throw new IllegalArgumentException(
                    "Vui long nhap day du thong tin!"
            );
        }

        if (password == null || password.length() < 12
                || password.getBytes(
                StandardCharsets.UTF_8).length > 72
                || password.indexOf('\0') >= 0) {

            throw new IllegalArgumentException(
                    "Mat khau khong hop le!"
            );
        }

        if (!password.equals(confirmPassword)) {

            throw new IllegalArgumentException(
                    "Mat khau xac nhan khong khop!"
            );
        }

        String passwordHash = BCrypt.hashpw(
                password,
                BCrypt.gensalt(12)
        );

        taiKhoanDAO.register(
                email.trim().toLowerCase(Locale.ROOT),
                passwordHash,
                hoTen.trim(),
                soDienThoai
        );
    }
}
