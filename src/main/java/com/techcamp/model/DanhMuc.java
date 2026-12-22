package com.techcamp.model;

public class DanhMuc {

    private final long id;
    private final String tenVi;
    private final String tenEn;
    private final String slugVi;
    private final String slugEn;
    private final Integer thuTu;

    public DanhMuc(long id,
                   String tenVi,
                   String tenEn,
                   String slugVi,
                   String slugEn,
                   Integer thuTu) {

        this.id = id;
        this.tenVi = tenVi;
        this.tenEn = tenEn;
        this.slugVi = slugVi;
        this.slugEn = slugEn;
        this.thuTu = thuTu;
    }

    public long getId() {
        return id;
    }

    public String getTenVi() {
        return tenVi;
    }

    public String getTenEn() {
        return tenEn;
    }

    public String getSlugVi() {
        return slugVi;
    }

    public String getSlugEn() {
        return slugEn;
    }

    public Integer getThuTu() {
        return thuTu;
    }
}