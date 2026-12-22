package com.techcamp.util;

import com.techcamp.model.*;

public class TestTaiKhoan {

    public static void main(String[] args) {

        TaiKhoan tk = TaiKhoanFactory.create(
                1L,
                "admin@example.com",
                "Admin TechCamp",
                "HOAT_DONG",
                LoaiTaiKhoan.ADMIN
        );

        System.out.println(tk.getHoTen());
        System.out.println(tk.getLoaiTaiKhoan());
        System.out.println(tk.isHoatDong());

        System.out.println(
                tk.getClass().getSimpleName()
        );
    }
}