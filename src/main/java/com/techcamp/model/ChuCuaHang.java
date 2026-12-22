package com.techcamp.model;

public class ChuCuaHang extends TaiKhoan {

    public ChuCuaHang(long id, String email,
                      String hoTen, String trangThai) {

        super(id, email, hoTen, trangThai);
    }

    @Override
    public LoaiTaiKhoan getLoaiTaiKhoan() {
        return LoaiTaiKhoan.CHU_CUA_HANG;
    }
}