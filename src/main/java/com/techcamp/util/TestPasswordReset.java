package com.techcamp.util;

import com.techcamp.service.PasswordResetService;

public class TestPasswordReset {

    public static void main(String[] args) {

        PasswordResetService service =
                new PasswordResetService();

        try {

            String email = System.getenv("TEST_RESET_EMAIL");

            if (email == null || email.isBlank()) {
                throw new IllegalStateException(
                        "Chua cau hinh email kiem thu"
                );
            }

            service.requestOtp(email);

            System.out.println(
                    "Da xu ly yeu cau quen mat khau!"
            );

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
