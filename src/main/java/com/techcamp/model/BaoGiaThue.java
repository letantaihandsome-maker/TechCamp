package com.techcamp.model;

import java.math.BigDecimal;

public class BaoGiaThue {

    private final int soNgayThue;
    private final long soThietBiTrong;

    private final BigDecimal tienThue;
    private final BigDecimal tienCoc;
    private final BigDecimal tongDuKien;

    public BaoGiaThue(
            int soNgayThue,
            long soThietBiTrong,
            BigDecimal tienThue,
            BigDecimal tienCoc,
            BigDecimal tongDuKien) {

        this.soNgayThue = soNgayThue;
        this.soThietBiTrong = soThietBiTrong;
        this.tienThue = tienThue;
        this.tienCoc = tienCoc;
        this.tongDuKien = tongDuKien;
    }

    public int getSoNgayThue() {
        return soNgayThue;
    }

    public long getSoThietBiTrong() {
        return soThietBiTrong;
    }

    public BigDecimal getTienThue() {
        return tienThue;
    }

    public BigDecimal getTienCoc() {
        return tienCoc;
    }

    public BigDecimal getTongDuKien() {
        return tongDuKien;
    }
}