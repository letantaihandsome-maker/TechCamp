package com.techcamp.util;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.security.GeneralSecurityException;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Locale;

public class OtpUtil {

    private static final SecureRandom RANDOM =
            new SecureRandom();

    public static String generateOtp() {
        return String.format(
                Locale.ROOT,
                "%06d",
                RANDOM.nextInt(1_000_000)
        );
    }

    public static String hashOtp(
            String email, String otp
    ) throws GeneralSecurityException {

        String secret = System.getenv("OTP_SECRET");

        if (secret == null) {
            throw new IllegalStateException(
                    "Chua cau hinh OTP_SECRET"
            );
        }

        byte[] key = Base64.getDecoder().decode(secret);

        if (key.length < 32) {
            throw new IllegalStateException(
                    "OTP_SECRET khong du dai"
            );
        }

        Mac mac = Mac.getInstance("HmacSHA256");

        mac.init(new SecretKeySpec(key, "HmacSHA256"));

        String data =
                email.trim().toLowerCase(Locale.ROOT)
                        + ":" + otp;

        byte[] hash = mac.doFinal(
                data.getBytes(StandardCharsets.UTF_8)
        );

        return HexFormat.of().formatHex(hash);
    }
}
