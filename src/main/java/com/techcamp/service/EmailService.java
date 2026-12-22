package com.techcamp.service;

import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.util.Properties;

public class EmailService {

    private final String mailUser =
            System.getenv("MAIL_USER");

    private final String mailPassword =
            System.getenv("MAIL_APP_PASSWORD");

    private void sendEmail(String toEmail,
                           String otp,
                           String subject,
                           String purpose)
            throws MessagingException {

        if (mailUser == null || mailUser.isBlank()
                || mailPassword == null
                || mailPassword.isBlank()) {
            throw new IllegalStateException(
                    "Chua cau hinh Gmail SMTP");
        }

        Properties props = new Properties();

        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.starttls.required", "true");
        props.put("mail.smtp.ssl.checkserveridentity", "true");
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");
        props.put("mail.smtp.writetimeout", "10000");

        Session session = Session.getInstance(
                props,
                new Authenticator() {
                    @Override
                    protected PasswordAuthentication
                    getPasswordAuthentication() {
                        return new PasswordAuthentication(
                                mailUser,
                                mailPassword
                        );
                    }
                }
        );

        Message message = new MimeMessage(session);

        message.setFrom(new InternetAddress(mailUser));

        message.setRecipient(
                Message.RecipientType.TO,
                new InternetAddress(toEmail, true)
        );

        ((MimeMessage) message).setSubject(
                subject,
                "UTF-8"
        );

        String content = """
                Xin chào!
        
                Mã OTP %s của bạn là: %s
        
                Mã OTP có hiệu lực trong 5 phút.
                Không chia sẻ mã OTP với người khác.
        
                Trân trọng,
                Đội ngũ TechCamp
        """.formatted(purpose, otp);

        ((MimeMessage) message).setText(content, "UTF-8");

        Transport.send(message);
    }

    // Gửi OTP đăng ký
    public void sendOtp(String email, String otp)
            throws MessagingException {

        sendEmail(
                email,
                otp,
                "TechCamp - Xác thực email",
                "xác thực email"
        );
    }

    // Gửi OTP quên mật khẩu
    public void sendResetOtp(String email, String otp)
            throws MessagingException {

        sendEmail(
                email,
                otp,
                "TechCamp - Đặt lại mật khẩu",
                "đặt lại mật khẩu"
        );
    }
}