package com.techcamp.model;

public class MauSanPhamChiTiet {

    private final MauSanPham sanPham;
    private final String moTa;
    private final String thongSo;

    private final long tongThietBi;
    private final long soThietBiSanSang;

    public MauSanPhamChiTiet(
            MauSanPham sanPham,
            String moTa,
            String thongSo,
            long tongThietBi,
            long soThietBiSanSang) {

        this.sanPham = sanPham;
        this.moTa = moTa;
        this.thongSo = thongSo;
        this.tongThietBi = tongThietBi;
        this.soThietBiSanSang = soThietBiSanSang;
    }

    public MauSanPham getSanPham() {
        return sanPham;
    }

    public String getMoTa() {
        return moTa;
    }

    public String getThongSo() {
        return thongSo;
    }

    public long getTongThietBi() {
        return tongThietBi;
    }

    public long getSoThietBiSanSang() {
        return soThietBiSanSang;
    }
}