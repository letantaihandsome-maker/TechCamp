<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Xác thực OTP - TechCamp</title>
</head>
<body>

<h1>Xác thực OTP quên mật khẩu</h1>

<p>Nếu tài khoản đủ điều kiện,
    hệ thống sẽ gửi mã OTP đến email của bạn.</p>

<c:if test="${not empty error}">
    <p style="color:red">
        <c:out value="${error}"/>
    </p>
</c:if>

<form action="${pageContext.request.contextPath}/verify-reset-otp"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <label>Mã OTP:</label>

    <input type="text" name="otp"
           maxlength="6"
           pattern="[0-9]{6}"
           inputmode="numeric"
           autocomplete="one-time-code"
           required>

    <button type="submit">Xác thực</button>

</form>

<br>

<form action="${pageContext.request.contextPath}/verify-reset-otp"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <input type="hidden" name="action" value="resend">

    <button type="submit">Gửi lại OTP</button>

</form>

</body>
</html>