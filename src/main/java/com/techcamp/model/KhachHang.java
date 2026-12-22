package com.techcamp.model;

public class KhachHang extends TaiKhoan {

    public KhachHang(long id, String email,
                     String hoTen, String trangThai) {

        super(id, email, hoTen, trangThai);
    }

    @Override
    public LoaiTaiKhoan getLoaiTaiKhoan() {
        return LoaiTaiKhoan.KHACH_HANG;
    }
}