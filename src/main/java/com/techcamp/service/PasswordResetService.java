package com.techcamp.service;

import com.techcamp.dao.PasswordResetDAO;
import com.techcamp.util.OtpUtil;

import org.mindrot.jbcrypt.BCrypt;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Optional;

public class PasswordResetService {

    private final PasswordResetDAO dao =
            new PasswordResetDAO();

    private final EmailService emailService =
            new EmailService();

    private static final SecureRandom RANDOM =
            new SecureRandom();

    // Gửi OTP quên mật khẩu
    public void requestOtp(String email)
            throws Exception {

        if (email == null || email.isBlank()) {
            return;
        }

        email = email.trim().toLowerCase(Locale.ROOT);

        String otp = OtpUtil.generateOtp();

        String otpHash = OtpUtil.hashOtp(
                email, "PASSWORD_RESET:" + otp
        );

        if (dao.saveOtp(email, otpHash)) {
            emailService.sendResetOtp(email, otp);
        }
    }

    // Xác thực OTP và cấp reset token
    public Optional<String> verifyOtp(String email,
                                      String otp)
            throws Exception {

        if (email == null || otp == null
                || !otp.matches("[0-9]{6}")) {

            return Optional.empty();
        }

        String otpHash = OtpUtil.hashOtp(
                email, "PASSWORD_RESET:" + otp
        );

        String token = generateToken();

        String tokenHash = hashToken(token);

        if (dao.verifyOtp(email, otpHash, tokenHash)) {

            return Optional.of(token);
        }

        return Optional.empty();
    }

    // Đặt lại mật khẩu
    public boolean resetPassword(
            String email,
            String token,
            String password,
            String confirmPassword)
            throws Exception {

        if (email == null || token == null
                || token.isBlank()) {
            return false;
        }

        if (password == null
                || password.length() < 12
                || password.getBytes(
                StandardCharsets.UTF_8).length > 72
                || password.indexOf('\0') >= 0) {

            throw new IllegalArgumentException(
                    "Mật khẩu không hợp lệ!"
            );
        }

        if (!password.equals(confirmPassword)) {

            throw new IllegalArgumentException(
                    "Mật khẩu xác nhận không khớp!"
            );
        }

        String passwordHash = BCrypt.hashpw(
                password,
                BCrypt.gensalt(12)
        );

        return dao.resetPassword(
                email,
                hashToken(token),
                passwordHash
        );
    }

    // Tạo token ngẫu nhiên
    private String generateToken() {

        byte[] bytes = new byte[32];

        RANDOM.nextBytes(bytes);

        return Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(bytes);
    }

    // Băm token bằng SHA-256
    private String hashToken(String token)
            throws Exception {

        MessageDigest digest =
                MessageDigest.getInstance("SHA-256");

        byte[] hash = digest.digest(
                token.getBytes(StandardCharsets.UTF_8)
        );

        return HexFormat.of().formatHex(hash);
    }
}