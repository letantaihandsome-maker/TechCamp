package com.techcamp.model;

public class NhanVien extends TaiKhoan {

    public NhanVien(long id, String email,
                    String hoTen, String trangThai) {

        super(id, email, hoTen, trangThai);
    }

    @Override
    public LoaiTaiKhoan getLoaiTaiKhoan() {
        return LoaiTaiKhoan.NHAN_VIEN;
    }
}