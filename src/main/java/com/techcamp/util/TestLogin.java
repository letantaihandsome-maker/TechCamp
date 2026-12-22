package com.techcamp.util;

import com.techcamp.service.AuthService;

import java.util.Scanner;

public class TestLogin {

    public static void main(String[] args) throws Exception {

        AuthService service = new AuthService();
        Scanner sc = new Scanner(System.in);

        System.out.print("Email: ");
        String email = sc.nextLine();

        System.out.print("Password: ");
        String password = sc.nextLine();

        var result = service.login(email, password);

        if (result.isPresent()) {

            var tk = result.get();

            System.out.println("Dang nhap thanh cong!");
            System.out.println("Ho ten: " + tk.getHoTen());
            System.out.println("Vai tro: " + tk.getLoaiTaiKhoan());

        } else {

            System.out.println("Dang nhap that bai!");
        }
    }
}