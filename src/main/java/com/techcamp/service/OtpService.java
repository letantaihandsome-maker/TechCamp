package com.techcamp.service;

import com.techcamp.dao.OtpDAO;
import com.techcamp.util.OtpUtil;

public class OtpService {

    private final OtpDAO otpDAO = new OtpDAO();

    public String createOtp(String email) throws Exception {

        String otp = OtpUtil.generateOtp();

        otpDAO.saveOtp(
                email,
                OtpUtil.hashOtp(email, otp)
        );

        // Trả về để chuyển cho dịch vụ gửi email
        return otp;
    }

    public boolean verifyOtp(String email, String otp)
            throws Exception {

        if (otp == null || !otp.matches("[0-9]{6}")) {
            return false;
        }

        return otpDAO.verifyOtp(
                email,
                OtpUtil.hashOtp(email, otp)
        );
    }
}