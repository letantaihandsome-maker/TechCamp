package com.techcamp.util;

import com.techcamp.service.EmailService;

public class TestEmail {

    public static void main(String[] args) {

        EmailService service = new EmailService();

        try {

            String email = System.getenv("MAIL_USER");

            String otp = OtpUtil.generateOtp();

            service.sendOtp(email, otp);

            System.out.println("Gui email thanh cong!");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}