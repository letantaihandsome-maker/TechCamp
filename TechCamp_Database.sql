-- TechCamp | PostgreSQL 16+ | 37 tables | 4 account roles
-- Adapted from project specification v1.3 to Servlet/JSP/JDBC.
-- Run ONCE in a NEW empty database (e.g. techcamp_full). No DROP statements.
-- The schema includes structural constraints and selected core triggers.
-- Remaining business procedures, permission grants, and end-to-end tests are separate work.
BEGIN;

CREATE SCHEMA IF NOT EXISTS core;
CREATE SCHEMA IF NOT EXISTS api;
DO $$ BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'core') THEN
        RAISE EXCEPTION 'Schema core is not empty. Use a new database to protect existing data.';
    END IF;
END $$;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Accounts and identification (3)
CREATE TABLE core.nguoi_dung (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    loai_tai_khoan VARCHAR(20) NOT NULL CHECK (loai_tai_khoan IN ('KHACH_HANG','NHAN_VIEN','CHU_CUA_HANG','ADMIN')),
    ngon_ngu CHAR(2) NOT NULL DEFAULT 'vi' CHECK (ngon_ngu IN ('vi','en')),
    email VARCHAR(255) UNIQUE NOT NULL CHECK (email = lower(email)),
    mat_khau_hash VARCHAR(100) NOT NULL, ho_ten VARCHAR(150) NOT NULL, so_dien_thoai VARCHAR(20),
    trang_thai VARCHAR(20) NOT NULL DEFAULT 'HOAT_DONG' CHECK (trang_thai IN ('HOAT_DONG','KHOA','CHO_KICH_HOAT')),
    diem_tich_luy INT NOT NULL DEFAULT 0 CHECK (diem_tich_luy >= 0),
    trang_thai_ekyc VARCHAR(20) NOT NULL DEFAULT 'CHUA_XAC_THUC' CHECK (trang_thai_ekyc IN ('CHUA_XAC_THUC','CHO_DUYET','DA_XAC_THUC','TU_CHOI','HET_HAN')),
    hang_uy_tin VARCHAR(20) NOT NULL DEFAULT 'MOI' CHECK (hang_uy_tin IN ('MOI','TIEU_CHUAN','THAN_THIET')),
    bi_khoa_dat_don_den TIMESTAMPTZ, ma_nhan_vien VARCHAR(20) UNIQUE, ngay_vao_lam DATE,
    so_lan_dang_nhap_sai INT NOT NULL DEFAULT 0 CHECK (so_lan_dang_nhap_sai >= 0), khoa_den TIMESTAMPTZ,
    email_da_xac_thuc BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK ((loai_tai_khoan = 'KHACH_HANG' AND ma_nhan_vien IS NULL) OR (loai_tai_khoan <> 'KHACH_HANG' AND ma_nhan_vien IS NOT NULL))
);
CREATE TABLE core.ho_so_ekyc (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    khach_hang_id BIGINT UNIQUE NOT NULL REFERENCES core.nguoi_dung(id),
    so_cccd_ma_hoa BYTEA, so_cccd_4_so_cuoi VARCHAR(4), ho_ten_cccd VARCHAR(150), ngay_sinh DATE,
    que_quan VARCHAR(255), ngay_het_han_cccd DATE,
    anh_mat_truoc_uri TEXT, anh_mat_sau_uri TEXT, anh_selfie_uri TEXT,
    do_khop_khuon_mat NUMERIC(5,2) CHECK (do_khop_khuon_mat BETWEEN 0 AND 100),
    nha_cung_cap VARCHAR(20) DEFAULT 'MOCK', ma_tham_chieu_ncc VARCHAR(100),
    trang_thai VARCHAR(20) NOT NULL CHECK (trang_thai IN ('CHO_DUYET','DA_XAC_THUC','TU_CHOI','HET_HAN')),
    xac_thuc_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.refresh_token (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nguoi_dung_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    token_hash CHAR(64) UNIQUE NOT NULL, het_han TIMESTAMPTZ NOT NULL, bi_thu_hoi BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Catalog and stock (6, including order consumables created later)
CREATE TABLE core.danh_muc (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ten_vi VARCHAR(100) NOT NULL, ten_en VARCHAR(100) NOT NULL,
    slug_vi VARCHAR(120) UNIQUE NOT NULL, slug_en VARCHAR(120) UNIQUE NOT NULL,
    mo_ta_vi TEXT, mo_ta_en TEXT, thu_tu INT DEFAULT 0, hien_thi BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.mau_san_pham (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    danh_muc_id BIGINT NOT NULL REFERENCES core.danh_muc(id),
    ten_vi VARCHAR(200) NOT NULL, ten_en VARCHAR(200) NOT NULL,
    slug_vi VARCHAR(220) UNIQUE NOT NULL, slug_en VARCHAR(220) UNIQUE NOT NULL,
    meta_title_vi VARCHAR(70), meta_title_en VARCHAR(70), meta_description_vi VARCHAR(170), meta_description_en VARCHAR(170),
    mo_ta_vi TEXT, mo_ta_en TEXT, mo_ta_thong_so JSONB, anh_chinh_uri TEXT, anh_thu_vien JSONB DEFAULT '[]',
    don_gia_ngay NUMERIC(14,0) NOT NULL CHECK (don_gia_ngay > 0),
    don_gia_tuan NUMERIC(14,0) NOT NULL CHECK (don_gia_tuan > 0),
    tien_coc NUMERIC(14,0) NOT NULL CHECK (tien_coc > 0),
    gia_tri_thi_truong NUMERIC(14,0) NOT NULL CHECK (gia_tri_thi_truong > 0),
    checklist_phu_kien JSONB DEFAULT '[]', hien_thi BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (don_gia_tuan <= 7 * don_gia_ngay), CHECK (tien_coc BETWEEN gia_tri_thi_truong * 0.3 AND gia_tri_thi_truong * 0.5)
);
CREATE TABLE core.bang_chi_phi_sua_chua (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mau_san_pham_id BIGINT NOT NULL REFERENCES core.mau_san_pham(id),
    ten_hang_muc_vi VARCHAR(150) NOT NULL, ten_hang_muc_en VARCHAR(150) NOT NULL,
    chi_phi NUMERIC(14,0) NOT NULL CHECK (chi_phi >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.thiet_bi_vat_ly (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mau_san_pham_id BIGINT NOT NULL REFERENCES core.mau_san_pham(id),
    serial_number VARCHAR(60) UNIQUE NOT NULL, barcode VARCHAR(60) UNIQUE NOT NULL,
    trang_thai VARCHAR(20) NOT NULL DEFAULT 'SAN_SANG' CHECK (trang_thai IN ('SAN_SANG','DA_GIU_CHO','DANG_THUE','CHO_KIEM_TRA','DANG_BAO_TRI','HONG_NANG','NGUNG_DUNG')),
    ngay_nhap_kho DATE NOT NULL, gia_von NUMERIC(14,0) NOT NULL CHECK (gia_von > 0), tinh_trang_ngoai_quan VARCHAR(255),
    tong_ngay_da_thue INT NOT NULL DEFAULT 0 CHECK (tong_ngay_da_thue >= 0),
    so_luot_thue_tu_bao_tri_cuoi INT NOT NULL DEFAULT 0 CHECK (so_luot_thue_tu_bao_tri_cuoi >= 0),
    ngay_bao_tri_cuoi DATE, ngay_bao_tri_ke_tiep DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.vat_tu (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ten_vi VARCHAR(150) NOT NULL, ten_en VARCHAR(150) NOT NULL, don_vi_vi VARCHAR(20), don_vi_en VARCHAR(20),
    so_luong_ton INT NOT NULL CHECK (so_luong_ton >= 0), don_gia_thue_them NUMERIC(14,0) NOT NULL CHECK (don_gia_thue_them >= 0),
    hien_thi BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Promotions (5, including history tables created later)
CREATE TABLE core.combo (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ten_vi VARCHAR(200) NOT NULL, ten_en VARCHAR(200) NOT NULL,
    slug_vi VARCHAR(220) UNIQUE NOT NULL, slug_en VARCHAR(220) UNIQUE NOT NULL,
    mo_ta_vi TEXT, mo_ta_en TEXT, meta_title_vi VARCHAR(70), meta_title_en VARCHAR(70),
    meta_description_vi VARCHAR(170), meta_description_en VARCHAR(170),
    phan_tram_giam NUMERIC(4,1) NOT NULL CHECK (phan_tram_giam BETWEEN 12 AND 20), hien_thi BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.combo_chi_tiet (
    combo_id BIGINT NOT NULL REFERENCES core.combo(id), mau_san_pham_id BIGINT NOT NULL REFERENCES core.mau_san_pham(id),
    so_luong INT NOT NULL DEFAULT 1 CHECK (so_luong > 0), PRIMARY KEY (combo_id,mau_san_pham_id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.voucher (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma VARCHAR(40) UNIQUE NOT NULL,
    loai VARCHAR(20) NOT NULL CHECK (loai IN ('PHAN_TRAM','SO_TIEN_CO_DINH')),
    gia_tri NUMERIC(14,0) NOT NULL CHECK (gia_tri > 0), giam_toi_da NUMERIC(14,0) CHECK (giam_toi_da > 0),
    don_toi_thieu NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (don_toi_thieu >= 0),
    bat_dau TIMESTAMPTZ NOT NULL, ket_thuc TIMESTAMPTZ NOT NULL CHECK (ket_thuc > bat_dau),
    tong_luot_phat_hanh INT NOT NULL CHECK (tong_luot_phat_hanh > 0), da_dung INT NOT NULL DEFAULT 0 CHECK (da_dung >= 0 AND da_dung <= tong_luot_phat_hanh),
    nguon VARCHAR(20) NOT NULL DEFAULT 'ADMIN' CHECK (nguon IN ('ADMIN','DOI_DIEM')),
    khach_hang_id BIGINT REFERENCES core.nguoi_dung(id), trang_thai VARCHAR(20) NOT NULL DEFAULT 'HIEU_LUC',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (loai <> 'PHAN_TRAM' OR gia_tri BETWEEN 1 AND 100), CHECK (loai <> 'SO_TIEN_CO_DINH' OR giam_toi_da IS NULL)
);

-- Configuration is created before rental tables because schedule triggers read it.
CREATE TABLE core.cau_hinh_he_thong (
    khoa VARCHAR(100) PRIMARY KEY, gia_tri TEXT NOT NULL,
    kieu VARCHAR(10) NOT NULL CHECK (kieu IN ('INT','DECIMAL','STRING','JSON','BOOL','TIME')),
    mo_ta TEXT, cap_nhat_boi BIGINT REFERENCES core.nguoi_dung(id), cap_nhat_luc TIMESTAMPTZ NOT NULL DEFAULT now()
);
INSERT INTO core.cau_hinh_he_thong(khoa,gia_tri,kieu,mo_ta) VALUES ('buffer_gio','4','INT','Hours between rentals');

-- 4. Rental operations
CREATE TABLE core.don_thue (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ma_don VARCHAR(25) UNIQUE NOT NULL,
    khach_hang_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    nhan_vien_lap_id BIGINT REFERENCES core.nguoi_dung(id), nhan_vien_giao_id BIGINT REFERENCES core.nguoi_dung(id),
    kenh_dat VARCHAR(10) NOT NULL CHECK (kenh_dat IN ('ONLINE','TAI_QUAY')),
    trang_thai VARCHAR(30) NOT NULL DEFAULT 'NHAP' CHECK (trang_thai IN ('NHAP','CHO_THANH_TOAN','THANH_TOAN_THIEU','DA_XAC_NHAN','DANG_GIAO','DANG_THUE','CHO_KIEM_TRA','CHO_QUYET_TOAN','CHO_THANH_TOAN_BO_SUNG','HOAN_TAT','DA_HUY','NO_SHOW')),
    hinh_thuc_nhan VARCHAR(15) NOT NULL CHECK (hinh_thuc_nhan IN ('TAI_QUAY','GIAO_TAN_NOI')),
    thoi_gian_nhan TIMESTAMPTZ NOT NULL, thoi_gian_tra TIMESTAMPTZ NOT NULL CHECK (thoi_gian_tra > thoi_gian_nhan),
    thoi_gian_nhan_thuc_te TIMESTAMPTZ, thoi_gian_tra_thuc_te TIMESTAMPTZ,
    dia_chi_giao TEXT, giao_lat NUMERIC(9,6) CHECK (giao_lat BETWEEN -90 AND 90), giao_lng NUMERIC(9,6) CHECK (giao_lng BETWEEN -180 AND 180), khoang_cach_km NUMERIC(6,2) CHECK (khoang_cach_km >= 0),
    combo_id BIGINT REFERENCES core.combo(id), voucher_id BIGINT REFERENCES core.voucher(id),
    tong_gia_tri_thay_the NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tong_gia_tri_thay_the >= 0),
    tien_thue_co_ban NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tien_thue_co_ban >= 0),
    phu_thu_cuoi_tuan NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (phu_thu_cuoi_tuan >= 0),
    so_tien_giam_combo NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (so_tien_giam_combo >= 0),
    so_tien_giam NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (so_tien_giam >= 0),
    phi_giao_hang NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (phi_giao_hang >= 0),
    tien_vat_tu NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tien_vat_tu >= 0),
    tong_tien_thue NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tong_tien_thue >= 0),
    tien_coc_goc NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tien_coc_goc >= 0),
    giam_coc_uy_tin NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (giam_coc_uy_tin >= 0),
    tien_coc_chot NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tien_coc_chot >= 0),
    so_tien_phai_thanh_toan NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (so_tien_phai_thanh_toan >= 0),
    so_tien_da_thanh_toan NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (so_tien_da_thanh_toan >= 0),
    vi_tam_du NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (vi_tam_du >= 0),
    het_han_giu_cho TIMESTAMPTZ, ly_do_huy TEXT, huy_luc TIMESTAMPTZ, da_gui_nhac_gio_hang BOOLEAN NOT NULL DEFAULT false,
    session_id VARCHAR(64), utm_source VARCHAR(100), utm_medium VARCHAR(100), utm_campaign VARCHAR(100), chi_nhanh_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.chi_tiet_don_thue (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT NOT NULL REFERENCES core.don_thue(id) ON DELETE RESTRICT,
    thiet_bi_vat_ly_id BIGINT NOT NULL REFERENCES core.thiet_bi_vat_ly(id),
    so_ngay_thue INT NOT NULL CHECK (so_ngay_thue > 0),
    don_gia_ngay_chot NUMERIC(14,0) NOT NULL CHECK (don_gia_ngay_chot >= 0),
    don_gia_tuan_chot NUMERIC(14,0) NOT NULL CHECK (don_gia_tuan_chot >= 0),
    tien_coc_chot NUMERIC(14,0) NOT NULL CHECK (tien_coc_chot >= 0),
    gia_tri_thay_the_chot NUMERIC(14,0) NOT NULL CHECK (gia_tri_thay_the_chot >= 0),
    tien_thue_chot NUMERIC(14,0) NOT NULL CHECK (tien_thue_chot >= 0),
    phu_thu_cuoi_tuan_chot NUMERIC(14,0) NOT NULL CHECK (phu_thu_cuoi_tuan_chot >= 0),
    doanh_thu_phan_bo NUMERIC(14,0) NOT NULL CHECK (doanh_thu_phan_bo >= 0),
    khoang_giu_lich TSTZRANGE NOT NULL, dang_giu_lich BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (don_thue_id,thiet_bi_vat_ly_id),
    EXCLUDE USING gist (thiet_bi_vat_ly_id WITH =, khoang_giu_lich WITH &&) WHERE (dang_giu_lich)
);
CREATE TABLE core.chi_tiet_vat_tu_don_thue (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT NOT NULL REFERENCES core.don_thue(id), vat_tu_id BIGINT NOT NULL REFERENCES core.vat_tu(id),
    so_luong INT NOT NULL CHECK (so_luong > 0), don_gia_chot NUMERIC(14,0) NOT NULL CHECK (don_gia_chot >= 0),
    thanh_tien NUMERIC(14,0) NOT NULL CHECK (thanh_tien = don_gia_chot * so_luong),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), UNIQUE (don_thue_id,vat_tu_id)
);
CREATE TABLE core.voucher_su_dung (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    voucher_id BIGINT NOT NULL REFERENCES core.voucher(id), khach_hang_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    don_thue_id BIGINT UNIQUE NOT NULL REFERENCES core.don_thue(id), su_dung_luc TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), UNIQUE (voucher_id,khach_hang_id)
);
CREATE TABLE core.hop_dong_dien_tu (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT UNIQUE NOT NULL REFERENCES core.don_thue(id), ma_hop_dong VARCHAR(25) UNIQUE NOT NULL,
    pdf_uri TEXT NOT NULL, sha256_checksum CHAR(64) NOT NULL, otp_hash CHAR(64), otp_het_han TIMESTAMPTZ,
    so_lan_nhap_sai INT NOT NULL DEFAULT 0 CHECK (so_lan_nhap_sai >= 0), otp_verified BOOLEAN NOT NULL DEFAULT false,
    thoi_diem_ky TIMESTAMPTZ, dia_chi_ip INET, user_agent TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), CHECK (NOT otp_verified OR thoi_diem_ky IS NOT NULL)
);
CREATE TABLE core.giao_dich_thanh_toan (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT NOT NULL REFERENCES core.don_thue(id),
    phuong_thuc VARCHAR(10) NOT NULL CHECK (phuong_thuc IN ('PAYOS','TIEN_MAT')),
    loai VARCHAR(20) NOT NULL CHECK (loai IN ('THANH_TOAN_DON','THU_BO_SUNG','HOAN_COC','HOAN_TIEN_HUY')),
    chieu VARCHAR(3) NOT NULL CHECK (chieu IN ('THU','CHI')),
    so_tien NUMERIC(14,0) NOT NULL CHECK (so_tien > 0), ma_giao_dich VARCHAR(40) UNIQUE NOT NULL,
    trang_thai VARCHAR(20) NOT NULL CHECK (trang_thai IN ('KHOI_TAO','CHO_THANH_TOAN','THANH_CONG','THAT_BAI','HET_HAN')),
    payos_order_code BIGINT UNIQUE, payos_payment_link_id VARCHAR(100), payos_reference VARCHAR(100) UNIQUE,
    qr_vietqr TEXT, webhook_payload JSONB, chu_ky_hop_le BOOLEAN,
    nhan_vien_id BIGINT REFERENCES core.nguoi_dung(id), chung_tu_uri TEXT, thanh_toan_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK ((loai IN ('THANH_TOAN_DON','THU_BO_SUNG') AND chieu = 'THU') OR (loai IN ('HOAN_COC','HOAN_TIEN_HUY') AND chieu = 'CHI'))
);
CREATE TABLE core.bien_ban_hien_truong (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT NOT NULL REFERENCES core.don_thue(id), nhan_vien_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    loai_bien_ban VARCHAR(15) NOT NULL CHECK (loai_bien_ban IN ('BAN_GIAO','NHAN_TRA','HU_HONG')),
    dia_diem VARCHAR(15) CHECK (dia_diem IN ('CUA_HANG','TAN_NOI')), ghi_chu TEXT,
    da_xac_nhan BOOLEAN NOT NULL DEFAULT false, xac_nhan_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), CHECK (NOT da_xac_nhan OR xac_nhan_luc IS NOT NULL)
);
CREATE TABLE core.bien_ban_chi_tiet (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bien_ban_id BIGINT NOT NULL REFERENCES core.bien_ban_hien_truong(id),
    thiet_bi_vat_ly_id BIGINT NOT NULL REFERENCES core.thiet_bi_vat_ly(id), checklist JSONB NOT NULL CHECK (jsonb_typeof(checklist) = 'array'),
    tinh_trang_ghi_chu TEXT, UNIQUE (bien_ban_id,thiet_bi_vat_ly_id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.anh_bien_ban (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bien_ban_chi_tiet_id BIGINT NOT NULL REFERENCES core.bien_ban_chi_tiet(id),
    loai_anh VARCHAR(15) NOT NULL CHECK (loai_anh IN ('MAT_TRUOC','MAT_SAU','CHI_TIET','PHU_KIEN','KHAC')),
    uri TEXT NOT NULL, sha256 CHAR(64), chup_luc TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.bien_ban_hu_hong (
    bien_ban_id BIGINT PRIMARY KEY REFERENCES core.bien_ban_hien_truong(id),
    thiet_bi_vat_ly_id BIGINT NOT NULL REFERENCES core.thiet_bi_vat_ly(id),
    muc_do VARCHAR(10) NOT NULL CHECK (muc_do IN ('NHE','NANG','MAT')), mo_ta TEXT NOT NULL,
    cach_tinh VARCHAR(15) CHECK (cach_tinh IN ('BANG_CHI_PHI','KHAU_HAO')),
    hang_muc_chi_phi_id BIGINT REFERENCES core.bang_chi_phi_sua_chua(id),
    muc_boi_thuong_de_xuat NUMERIC(14,0) NOT NULL CHECK (muc_boi_thuong_de_xuat >= 0),
    muc_boi_thuong_duyet NUMERIC(14,0) CHECK (muc_boi_thuong_duyet >= 0),
    trang_thai VARCHAR(20) NOT NULL CHECK (trang_thai IN ('CHO_THONG_BAO','DA_THONG_BAO','KHIEU_NAI','CHO_PHAN_QUYET','DA_CHOT')),
    thong_bao_luc TIMESTAMPTZ, chu_duyet_id BIGINT REFERENCES core.nguoi_dung(id), duyet_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.khieu_nai (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bien_ban_id BIGINT UNIQUE NOT NULL REFERENCES core.bien_ban_hu_hong(bien_ban_id),
    khach_hang_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id), noi_dung TEXT NOT NULL, tep_dinh_kem JSONB,
    tao_luc TIMESTAMPTZ NOT NULL DEFAULT now(), phan_quyet VARCHAR(20) CHECK (phan_quyet IN ('GIU_NGUYEN','GIAM_MUC','HUY_KHAU_TRU')),
    muc_chot NUMERIC(14,0) CHECK (muc_chot >= 0), ly_do_phan_quyet TEXT, chu_duyet_id BIGINT REFERENCES core.nguoi_dung(id), phan_quyet_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.quyet_toan_coc (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT UNIQUE NOT NULL REFERENCES core.don_thue(id),
    tien_coc_da_thu NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tien_coc_da_thu >= 0),
    tien_du_chuyen_khoan NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (tien_du_chuyen_khoan >= 0),
    phi_tre NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (phi_tre >= 0), phi_boi_thuong NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (phi_boi_thuong >= 0),
    ket_qua_so_du NUMERIC(14,0) NOT NULL,
    trang_thai VARCHAR(25) NOT NULL CHECK (trang_thai IN ('CHO_DUYET','DA_DUYET','DA_HOAN','CHO_THU_BO_SUNG','HOAN_TAT')),
    de_xuat_boi BIGINT REFERENCES core.nguoi_dung(id), chu_duyet_id BIGINT REFERENCES core.nguoi_dung(id), duyet_luc TIMESTAMPTZ,
    giao_dich_hoan_id BIGINT REFERENCES core.giao_dich_thanh_toan(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (ket_qua_so_du = tien_coc_da_thu + tien_du_chuyen_khoan - phi_tre - phi_boi_thuong)
);
CREATE TABLE core.qr_don_thue (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT NOT NULL REFERENCES core.don_thue(id), step VARCHAR(10) NOT NULL CHECK (step IN ('HANDOVER','RETURN')),
    token_hash CHAR(64) UNIQUE NOT NULL, da_dung BOOLEAN NOT NULL DEFAULT false, dung_luc TIMESTAMPTZ,
    nhan_vien_quet_id BIGINT REFERENCES core.nguoi_dung(id), het_hieu_luc TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 5. Maintenance, ratings, analytics, SEO and operations
CREATE TABLE core.lich_su_bao_tri (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    thiet_bi_vat_ly_id BIGINT NOT NULL REFERENCES core.thiet_bi_vat_ly(id),
    loai VARCHAR(15) NOT NULL CHECK (loai IN ('DINH_KY','SUA_CHUA','VE_SINH')),
    nguon_de_xuat VARCHAR(20) CHECK (nguon_de_xuat IN ('TU_DONG_15_LUOT','TU_DONG_60_NGAY','BIEN_BAN','THU_CONG')),
    de_nghi_boi BIGINT REFERENCES core.nguoi_dung(id), trang_thai VARCHAR(20) NOT NULL CHECK (trang_thai IN ('DE_XUAT','DANG_THUC_HIEN','HOAN_THANH','HUY')),
    chi_phi NUMERIC(14,0) DEFAULT 0 CHECK (chi_phi >= 0), mo_ta TEXT, bat_dau TIMESTAMPTZ, ket_thuc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), CHECK (ket_thuc >= bat_dau)
);
CREATE TABLE core.danh_gia (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    don_thue_id BIGINT NOT NULL REFERENCES core.don_thue(id), khach_hang_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    mau_san_pham_id BIGINT NOT NULL REFERENCES core.mau_san_pham(id), so_sao SMALLINT NOT NULL CHECK (so_sao BETWEEN 1 AND 5),
    noi_dung TEXT, anh_uris JSONB NOT NULL DEFAULT '[]' CHECK (jsonb_typeof(anh_uris) = 'array'),
    trang_thai VARCHAR(15) NOT NULL DEFAULT 'CHO_DUYET' CHECK (trang_thai IN ('CHO_DUYET','DA_DUYET','TU_CHOI')),
    duyet_boi BIGINT REFERENCES core.nguoi_dung(id), duyet_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), UNIQUE (don_thue_id,mau_san_pham_id)
);
CREATE TABLE core.lich_su_diem (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    khach_hang_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id), don_thue_id BIGINT REFERENCES core.don_thue(id),
    danh_gia_id BIGINT UNIQUE REFERENCES core.danh_gia(id),
    loai VARCHAR(20) NOT NULL CHECK (loai IN ('CONG_DANH_GIA','DOI_VOUCHER','DIEU_CHINH')),
    so_diem INT NOT NULL, so_du_sau INT NOT NULL CHECK (so_du_sau >= 0), ghi_chu TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.bai_viet_seo (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    loai VARCHAR(10) NOT NULL CHECK (loai IN ('BLOG','LANDING')),
    tieu_de_vi VARCHAR(200) NOT NULL, tieu_de_en VARCHAR(200), slug_vi VARCHAR(220) UNIQUE NOT NULL, slug_en VARCHAR(220) UNIQUE,
    meta_title_vi VARCHAR(70), meta_title_en VARCHAR(70), meta_description_vi VARCHAR(170), meta_description_en VARCHAR(170),
    og_image_uri TEXT, noi_dung_html_vi TEXT, noi_dung_html_en TEXT, tu_khoa_vi TEXT, tu_khoa_en TEXT, schema_json JSONB,
    combo_id BIGINT REFERENCES core.combo(id), mau_san_pham_id BIGINT REFERENCES core.mau_san_pham(id),
    trang_thai VARCHAR(10) NOT NULL DEFAULT 'NHAP' CHECK (trang_thai IN ('NHAP','XUAT_BAN')),
    tac_gia_id BIGINT REFERENCES core.nguoi_dung(id), xuat_ban_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (trang_thai <> 'XUAT_BAN' OR (tieu_de_en IS NOT NULL AND slug_en IS NOT NULL AND noi_dung_html_en IS NOT NULL AND meta_title_en IS NOT NULL AND meta_description_en IS NOT NULL AND tu_khoa_en IS NOT NULL))
);
CREATE TABLE core.event_tracking_log (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id VARCHAR(64) NOT NULL, nguoi_dung_id BIGINT REFERENCES core.nguoi_dung(id),
    event_name VARCHAR(30) NOT NULL CHECK (event_name IN ('page_view','product_view','check_availability','add_to_cart','begin_checkout','purchase')),
    mau_san_pham_id BIGINT REFERENCES core.mau_san_pham(id), don_thue_id BIGINT REFERENCES core.don_thue(id),
    utm_source VARCHAR(100), utm_medium VARCHAR(100), utm_campaign VARCHAR(100),
    device_type VARCHAR(10) CHECK (device_type IN ('Mobile','Desktop')), referrer_url TEXT, ip_hash CHAR(64), user_agent TEXT,
    la_bot BOOLEAN NOT NULL DEFAULT false, created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.audit_log (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ten_bang VARCHAR(60) NOT NULL, ban_ghi_id VARCHAR(40) NOT NULL,
    loai_thao_tac VARCHAR(10) NOT NULL CHECK (loai_thao_tac IN ('INSERT','UPDATE','DELETE')),
    du_lieu_cu JSONB, du_lieu_moi JSONB, nguoi_thuc_hien_id BIGINT, thoi_gian TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.nhat_ky_dang_nhap (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, email VARCHAR(255), nguoi_dung_id BIGINT REFERENCES core.nguoi_dung(id),
    thanh_cong BOOLEAN NOT NULL, ly_do VARCHAR(50), dia_chi_ip INET, user_agent TEXT, thoi_gian TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.payos_webhook_log (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, raw_payload JSONB NOT NULL, chu_ky_hop_le BOOLEAN NOT NULL,
    ket_qua_xu_ly VARCHAR(25) NOT NULL CHECK (ket_qua_xu_ly IN ('OK','SAI_CHU_KY','KHONG_TIM_THAY_DON','SO_TIEN_LECH','LAP')),
    don_thue_id BIGINT REFERENCES core.don_thue(id), thoi_gian TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.rate_limit_log (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, nhom VARCHAR(30) NOT NULL, khoa_gioi_han CHAR(64) NOT NULL,
    dia_chi_ip INET, nguoi_dung_id BIGINT REFERENCES core.nguoi_dung(id), endpoint VARCHAR(150),
    so_lan_vi_pham INT NOT NULL DEFAULT 1 CHECK (so_lan_vi_pham > 0), bi_chan_den TIMESTAMPTZ, thoi_gian TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.ngay_le_tet (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ngay DATE UNIQUE NOT NULL, ten_vi VARCHAR(100) NOT NULL, ten_en VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.ngay_dong_cua (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ngay DATE UNIQUE NOT NULL, ly_do VARCHAR(200), khai_bao_boi BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE core.thong_bao (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, nguoi_dung_id BIGINT NOT NULL REFERENCES core.nguoi_dung(id),
    kenh VARCHAR(5) NOT NULL CHECK (kenh IN ('WEB','EMAIL')), loai VARCHAR(30) NOT NULL,
    tieu_de VARCHAR(200), noi_dung TEXT, da_doc BOOLEAN NOT NULL DEFAULT false, gui_luc TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Indexes for typical lookups and dashboard filters.
CREATE INDEX idx_mau_san_pham_danh_muc ON core.mau_san_pham(danh_muc_id);
CREATE INDEX idx_thiet_bi_mau_trang_thai ON core.thiet_bi_vat_ly(mau_san_pham_id,trang_thai);
CREATE INDEX idx_don_thue_khach_hang ON core.don_thue(khach_hang_id);
CREATE INDEX idx_don_thue_trang_thai ON core.don_thue(trang_thai);
CREATE INDEX idx_don_thue_nhan ON core.don_thue(thoi_gian_nhan);
CREATE INDEX idx_don_thue_created ON core.don_thue(created_at);
CREATE INDEX idx_don_thue_utm ON core.don_thue(utm_source,utm_campaign);
CREATE INDEX idx_chi_tiet_don_thue ON core.chi_tiet_don_thue(don_thue_id);
CREATE INDEX idx_thanh_toan_don ON core.giao_dich_thanh_toan(don_thue_id);
CREATE INDEX idx_event_name_time ON core.event_tracking_log(event_name,created_at);
CREATE INDEX idx_event_utm ON core.event_tracking_log(utm_source,utm_campaign);
CREATE INDEX idx_event_session ON core.event_tracking_log(session_id);
CREATE INDEX idx_rate_time ON core.rate_limit_log(thoi_gian);
CREATE INDEX idx_rate_group_time ON core.rate_limit_log(nhom,thoi_gian);
CREATE INDEX idx_thong_bao_nguoi_dung ON core.thong_bao(nguoi_dung_id,da_doc);

-- Shared timestamps for all tables with updated_at.
CREATE FUNCTION core.fn_update_timestamp() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at := now(); RETURN NEW; END $$;
DO $$ DECLARE t RECORD; BEGIN
  FOR t IN SELECT table_name FROM information_schema.columns WHERE table_schema='core' AND column_name='updated_at' LOOP
    EXECUTE format('CREATE TRIGGER trg_updated_at BEFORE UPDATE ON core.%I FOR EACH ROW EXECUTE FUNCTION core.fn_update_timestamp()', t.table_name);
  END LOOP;
END $$;

-- Schedule calculation and exclusion constraint. For drafts explicitly insert dang_giu_lich=false.
CREATE FUNCTION core.fn_tinh_khoang_giu_lich() RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE v_nhan TIMESTAMPTZ; v_tra TIMESTAMPTZ; v_buffer INT; v_tt VARCHAR(20); v_don_tt VARCHAR(30);
BEGIN
  SELECT thoi_gian_nhan,thoi_gian_tra,trang_thai INTO STRICT v_nhan,v_tra,v_don_tt FROM core.don_thue WHERE id=NEW.don_thue_id FOR UPDATE;
  SELECT gia_tri::INT INTO STRICT v_buffer FROM core.cau_hinh_he_thong WHERE khoa='buffer_gio';
  IF v_buffer < 0 THEN RAISE EXCEPTION 'BUFFER_KHONG_HOP_LE'; END IF;
  IF v_don_tt IN ('DA_HUY','NO_SHOW','HOAN_TAT') AND NEW.dang_giu_lich THEN RAISE EXCEPTION 'DON_DA_KET_THUC'; END IF;
  SELECT trang_thai INTO STRICT v_tt FROM core.thiet_bi_vat_ly WHERE id=NEW.thiet_bi_vat_ly_id FOR SHARE;
  IF NEW.dang_giu_lich AND v_tt IN ('HONG_NANG','NGUNG_DUNG') THEN RAISE EXCEPTION 'THIET_BI_KHONG_KHA_DUNG'; END IF;
  NEW.khoang_giu_lich := tstzrange(v_nhan,v_tra+make_interval(hours=>v_buffer),'[)');
  RETURN NEW;
END $$;
CREATE TRIGGER trg_tinh_khoang_giu_lich BEFORE INSERT OR UPDATE OF don_thue_id,thiet_bi_vat_ly_id,dang_giu_lich,khoang_giu_lich ON core.chi_tiet_don_thue FOR EACH ROW EXECUTE FUNCTION core.fn_tinh_khoang_giu_lich();
CREATE FUNCTION core.fn_dong_bo_lich() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN UPDATE core.chi_tiet_don_thue SET khoang_giu_lich=khoang_giu_lich WHERE don_thue_id=NEW.id; RETURN NEW; END $$;
CREATE TRIGGER trg_dong_bo_lich AFTER UPDATE OF thoi_gian_nhan,thoi_gian_tra ON core.don_thue FOR EACH ROW WHEN (OLD.thoi_gian_nhan IS DISTINCT FROM NEW.thoi_gian_nhan OR OLD.thoi_gian_tra IS DISTINCT FROM NEW.thoi_gian_tra) EXECUTE FUNCTION core.fn_dong_bo_lich();

-- Price snapshot protection. Only operational columns may change after NHAP.
CREATE FUNCTION core.fn_khoa_gia_don() RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE allowed TEXT[] := ARRAY['trang_thai','so_tien_da_thanh_toan','vi_tam_du','nhan_vien_giao_id','thoi_gian_nhan_thuc_te','thoi_gian_tra_thuc_te','het_han_giu_cho','ly_do_huy','huy_luc','da_gui_nhac_gio_hang','updated_at'];
BEGIN
  IF OLD.trang_thai <> 'NHAP' AND (to_jsonb(OLD)-allowed) IS DISTINCT FROM (to_jsonb(NEW)-allowed) THEN RAISE EXCEPTION 'GIA_BI_KHOA'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_khoa_gia_don BEFORE UPDATE ON core.don_thue FOR EACH ROW EXECUTE FUNCTION core.fn_khoa_gia_don();

CREATE FUNCTION core.fn_khoa_gia_chi_tiet() RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE v_id BIGINT; v_tt VARCHAR(30); allowed TEXT[] := ARRAY['updated_at']; old_model BIGINT; new_model BIGINT;
BEGIN
  IF TG_OP='INSERT' THEN v_id:=NEW.don_thue_id; ELSE v_id:=OLD.don_thue_id; END IF;
  SELECT trang_thai INTO STRICT v_tt FROM core.don_thue WHERE id=v_id FOR UPDATE;
  IF TG_OP='UPDATE' AND NEW.don_thue_id IS DISTINCT FROM OLD.don_thue_id THEN RAISE EXCEPTION 'KHONG_DOI_DON_CHI_TIET'; END IF;
  IF v_tt <> 'NHAP' THEN
    IF TG_OP <> 'UPDATE' THEN RAISE EXCEPTION 'GIA_BI_KHOA'; END IF;
    IF TG_TABLE_NAME='chi_tiet_don_thue' THEN
      allowed:=allowed || ARRAY['thiet_bi_vat_ly_id','khoang_giu_lich','dang_giu_lich'];
      IF NEW.thiet_bi_vat_ly_id IS DISTINCT FROM OLD.thiet_bi_vat_ly_id THEN
        SELECT mau_san_pham_id INTO STRICT old_model FROM core.thiet_bi_vat_ly WHERE id=OLD.thiet_bi_vat_ly_id;
        SELECT mau_san_pham_id INTO STRICT new_model FROM core.thiet_bi_vat_ly WHERE id=NEW.thiet_bi_vat_ly_id;
        IF old_model<>new_model THEN RAISE EXCEPTION 'THIET_BI_KHAC_MAU'; END IF;
      END IF;
    END IF;
    IF (to_jsonb(OLD)-allowed) IS DISTINCT FROM (to_jsonb(NEW)-allowed) THEN RAISE EXCEPTION 'GIA_BI_KHOA'; END IF;
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END $$;
CREATE TRIGGER trg_khoa_gia_chi_tiet BEFORE INSERT OR UPDATE OR DELETE ON core.chi_tiet_don_thue FOR EACH ROW EXECUTE FUNCTION core.fn_khoa_gia_chi_tiet();
CREATE TRIGGER trg_khoa_gia_vat_tu BEFORE INSERT OR UPDATE OR DELETE ON core.chi_tiet_vat_tu_don_thue FOR EACH ROW EXECUTE FUNCTION core.fn_khoa_gia_chi_tiet();

-- Release reservations on terminal status. Full state validation belongs to the next migration.
CREATE FUNCTION core.fn_giai_phong_lich() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.trang_thai IN ('DA_HUY','NO_SHOW','HOAN_TAT') THEN
    UPDATE core.chi_tiet_don_thue SET dang_giu_lich=false WHERE don_thue_id=NEW.id AND dang_giu_lich;
  END IF; RETURN NEW;
END $$;
CREATE TRIGGER trg_giai_phong_lich AFTER UPDATE OF trang_thai ON core.don_thue FOR EACH ROW WHEN (OLD.trang_thai IS DISTINCT FROM NEW.trang_thai) EXECUTE FUNCTION core.fn_giai_phong_lich();

-- Append-only logs and signed contract integrity.
CREATE FUNCTION core.fn_chan_sua_log() RETURNS TRIGGER LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'LOG_CHI_GHI_THEM'; END $$;
CREATE TRIGGER trg_audit_append_only BEFORE UPDATE OR DELETE ON core.audit_log FOR EACH ROW EXECUTE FUNCTION core.fn_chan_sua_log();
CREATE TRIGGER trg_event_append_only BEFORE UPDATE OR DELETE ON core.event_tracking_log FOR EACH ROW EXECUTE FUNCTION core.fn_chan_sua_log();
CREATE TRIGGER trg_rate_append_only BEFORE UPDATE OR DELETE ON core.rate_limit_log FOR EACH ROW EXECUTE FUNCTION core.fn_chan_sua_log();
CREATE FUNCTION core.fn_khoa_hop_dong() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.otp_verified AND (TG_OP='DELETE' OR (OLD.pdf_uri,OLD.sha256_checksum,OLD.otp_verified,OLD.thoi_diem_ky) IS DISTINCT FROM (NEW.pdf_uri,NEW.sha256_checksum,NEW.otp_verified,NEW.thoi_diem_ky)) THEN RAISE EXCEPTION 'HOP_DONG_DA_KY'; END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END $$;
CREATE TRIGGER trg_khoa_hop_dong BEFORE UPDATE OR DELETE ON core.hop_dong_dien_tu FOR EACH ROW EXECUTE FUNCTION core.fn_khoa_hop_dong();

-- Basic review eligibility (points posting is a later transactional procedure).
CREATE FUNCTION core.fn_kiem_tra_danh_gia() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM core.don_thue d JOIN core.chi_tiet_don_thue ct ON ct.don_thue_id=d.id JOIN core.thiet_bi_vat_ly tb ON tb.id=ct.thiet_bi_vat_ly_id WHERE d.id=NEW.don_thue_id AND d.khach_hang_id=NEW.khach_hang_id AND d.trang_thai='HOAN_TAT' AND tb.mau_san_pham_id=NEW.mau_san_pham_id) THEN RAISE EXCEPTION 'KHONG_DU_DIEU_KIEN_DANH_GIA'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_kiem_tra_danh_gia BEFORE INSERT OR UPDATE OF don_thue_id,khach_hang_id,mau_san_pham_id ON core.danh_gia FOR EACH ROW EXECUTE FUNCTION core.fn_kiem_tra_danh_gia();

-- Basic reporting views; period-specific utilization/ROI and API procedures are pending.
CREATE VIEW core.v_canh_bao_qua_han AS SELECT id,ma_don,khach_hang_id,thoi_gian_tra,extract(epoch FROM now()-thoi_gian_tra)/60 AS so_phut_qua_han FROM core.don_thue WHERE trang_thai='DANG_THUE' AND thoi_gian_tra<now();
CREATE VIEW core.v_phieu_chuyen_doi AS SELECT utm_source,utm_campaign,event_name,count(DISTINCT session_id) AS so_phien FROM core.event_tracking_log WHERE NOT la_bot GROUP BY utm_source,utm_campaign,event_name;

COMMIT;

-- Expected result: 37. Do not run this file a second time in the same database.
SELECT count(*) AS tong_so_bang FROM information_schema.tables WHERE table_schema='core' AND table_type='BASE TABLE';
SELECT table_name FROM information_schema.tables WHERE table_schema='core' AND table_type='BASE TABLE' ORDER BY table_name;
