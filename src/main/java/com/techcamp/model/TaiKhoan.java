package com.techcamp.model;

public abstract class TaiKhoan {

    private long id;
    private String email;
    private String hoTen;
    private String trangThai;

    public TaiKhoan(long id, String email,
                    String hoTen, String trangThai) {
        this.id = id;
        this.email = email;
        this.hoTen = hoTen;
        this.trangThai = trangThai;
    }

    public long getId() {
        return id;
    }

    public String getEmail() {
        return email;
    }

    public String getHoTen() {
        return hoTen;
    }

    public String getTrangThai() {
        return trangThai;
    }

    public boolean isHoatDong() {
        return "HOAT_DONG".equals(trangThai);
    }

    public abstract LoaiTaiKhoan getLoaiTaiKhoan();
}
