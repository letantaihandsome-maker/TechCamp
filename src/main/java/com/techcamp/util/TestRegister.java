package com.techcamp.util;

import com.techcamp.service.AuthService;

public class TestRegister {

    public static void main(String[] args) {

        AuthService service = new AuthService();

        try {

            service.register(
                    "khachhang01@techcamp.test",  // Email
                    "DemoTechCamp@123",          // Mật khẩu
                    "DemoTechCamp@123",          // Xác nhận mật khẩu
                    "Khach hang 01",             // Họ tên
                    "0900000000"                 // Số điện thoại
            );

            System.out.println("Dang ky thanh cong!");

        } catch (Exception e) {

            System.out.println(e.getMessage());
        }
    }
}