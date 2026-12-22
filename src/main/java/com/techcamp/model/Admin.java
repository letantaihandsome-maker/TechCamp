package com.techcamp.model;

public class Admin extends TaiKhoan {

    public Admin(long id, String email,
                 String hoTen, String trangThai) {

        super(id, email, hoTen, trangThai);
    }

    @Override
    public LoaiTaiKhoan getLoaiTaiKhoan() {
        return LoaiTaiKhoan.ADMIN;
    }
}