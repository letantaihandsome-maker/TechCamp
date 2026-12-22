package com.techcamp.model;

import java.math.BigDecimal;

public class MauSanPham {

    private final long id;
    private final long danhMucId;
    private final String tenVi;
    private final String tenDanhMuc;
    private final String slugVi;

    private final BigDecimal donGiaNgay;
    private final BigDecimal donGiaTuan;
    private final BigDecimal tienCoc;

    public MauSanPham(
            long id,
            long danhMucId,
            String tenVi,
            String tenDanhMuc,
            String slugVi,
            BigDecimal donGiaNgay,
            BigDecimal donGiaTuan,
            BigDecimal tienCoc) {

        this.id = id;
        this.danhMucId = danhMucId;
        this.tenVi = tenVi;
        this.tenDanhMuc = tenDanhMuc;
        this.slugVi = slugVi;
        this.donGiaNgay = donGiaNgay;
        this.donGiaTuan = donGiaTuan;
        this.tienCoc = tienCoc;
    }

    public long getId() {
        return id;
    }

    public long getDanhMucId() {
        return danhMucId;
    }

    public String getTenVi() {
        return tenVi;
    }

    public String getTenDanhMuc() {
        return tenDanhMuc;
    }

    public String getSlugVi() {
        return slugVi;
    }

    public BigDecimal getDonGiaNgay() {
        return donGiaNgay;
    }

    public BigDecimal getDonGiaTuan() {
        return donGiaTuan;
    }

    public BigDecimal getTienCoc() {
        return tienCoc;
    }
}