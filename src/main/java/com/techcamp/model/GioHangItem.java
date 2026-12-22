package com.techcamp.model;

import java.io.Serializable;
import java.math.BigDecimal;

public class GioHangItem implements Serializable {

    private static final long serialVersionUID = 1L;

    private final long mauSanPhamId;
    private final String tenSanPham;
    private final String thoiGianNhan;
    private final String thoiGianTra;
    private final int soLuong;

    private final BigDecimal tienThue;
    private final BigDecimal tienCoc;

    public GioHangItem(
            long mauSanPhamId,
            String tenSanPham,
            String thoiGianNhan,
            String thoiGianTra,
            int soLuong,
            BigDecimal tienThue,
            BigDecimal tienCoc) {

        this.mauSanPhamId = mauSanPhamId;
        this.tenSanPham = tenSanPham;
        this.thoiGianNhan = thoiGianNhan;
        this.thoiGianTra = thoiGianTra;
        this.soLuong = soLuong;
        this.tienThue = tienThue;
        this.tienCoc = tienCoc;
    }

    public long getMauSanPhamId() {
        return mauSanPhamId;
    }

    public String getTenSanPham() {
        return tenSanPham;
    }

    public String getThoiGianNhan() {
        return thoiGianNhan;
    }

    public String getThoiGianTra() {
        return thoiGianTra;
    }

    public int getSoLuong() {
        return soLuong;
    }

    public BigDecimal getTienThue() {
        return tienThue;
    }

    public BigDecimal getTienCoc() {
        return tienCoc;
    }

    public BigDecimal getTongTien() {
        return tienThue.add(tienCoc);
    }
}
