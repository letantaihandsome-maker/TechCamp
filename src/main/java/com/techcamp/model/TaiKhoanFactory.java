
package com.techcamp.model;

public class TaiKhoanFactory {

    public static TaiKhoan create(
            long id,
            String email,
            String hoTen,
            String trangThai,
            LoaiTaiKhoan loai) {

        return switch (loai) {

            case KHACH_HANG ->
                    new KhachHang(id, email, hoTen, trangThai);

            case NHAN_VIEN ->
                    new NhanVien(id, email, hoTen, trangThai);

            case CHU_CUA_HANG ->
                    new ChuCuaHang(id, email, hoTen, trangThai);

            case ADMIN ->
                    new Admin(id, email, hoTen, trangThai);
        };
    }
}
