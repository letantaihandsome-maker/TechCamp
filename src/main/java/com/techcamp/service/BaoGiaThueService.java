package com.techcamp.service;

import com.techcamp.dao.BaoGiaThueDAO;
import com.techcamp.model.BaoGiaThue;

import java.sql.SQLException;
import java.time.*;
import java.util.Optional;

public class BaoGiaThueService {

    private final BaoGiaThueDAO dao =
            new BaoGiaThueDAO();

    private static final ZoneId ZONE =
            ZoneId.of("Asia/Ho_Chi_Minh");

    public Optional<BaoGiaThue> tinhBaoGia(
            long mauId,
            String thoiGianNhan,
            String thoiGianTra,
            int soLuong)
            throws SQLException {

        OffsetDateTime nhan =
                LocalDateTime.parse(thoiGianNhan)
                        .atZone(ZONE)
                        .toOffsetDateTime();

        OffsetDateTime tra =
                LocalDateTime.parse(thoiGianTra)
                        .atZone(ZONE)
                        .toOffsetDateTime();

        if (nhan.isBefore(OffsetDateTime.now())) {
            throw new IllegalArgumentException(
                    "Ngày thuê không được ở quá khứ!");
        }

        if (!tra.isAfter(nhan)) {
            throw new IllegalArgumentException(
                    "Ngày trả phải sau ngày thuê!");
        }

        if (Duration.between(nhan, tra)
                .compareTo(Duration.ofDays(365)) > 0) {

            throw new IllegalArgumentException(
                    "Thời gian thuê quá dài!");
        }

        if (soLuong < 1 || soLuong > 100) {
            throw new IllegalArgumentException(
                    "Số lượng không hợp lệ!");
        }

        return dao.getBaoGia(
                mauId, nhan, tra, soLuong
        );
    }
}