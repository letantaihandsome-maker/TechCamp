package com.techcamp.util;

import com.techcamp.service.OtpService;

public class TestOtp {

    public static void main(String[] args) {

        OtpService service = new OtpService();

        String email = "khachhang01@techcamp.test";

        try {
            String otp = service.createOtp(email);

            System.out.println("Tao OTP thanh cong!");

            boolean result = service.verifyOtp(email, otp);

            if (result) {
                System.out.println("Xac thuc email thanh cong!");
            } else {
                System.out.println("Xac thuc email that bai!");
            }

            boolean reuse = service.verifyOtp(email, otp);

            System.out.println("Su dung lai OTP: " + reuse);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}