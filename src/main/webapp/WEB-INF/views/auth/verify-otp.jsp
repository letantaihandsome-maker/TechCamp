<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Xác thực OTP - TechCamp</title>
</head>
<body>

<h1>Xác thực email</h1>

<p>Email:
    <c:out value="${sessionScope.pendingEmail}"/>
</p>

<c:if test="${not empty error}">
    <p style="color:red">
        <c:out value="${error}"/>
    </p>
</c:if>

<c:if test="${not empty notice}">
    <p><c:out value="${notice}"/></p>
</c:if>

<form action="${pageContext.request.contextPath}/verify-otp"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <label>Nhập mã OTP:</label>

    <input type="text" name="otp"
           maxlength="6"
           pattern="[0-9]{6}"
           inputmode="numeric"
           autocomplete="one-time-code"
           required>

    <button type="submit">Xác thực</button>

</form>

<br>

<form action="${pageContext.request.contextPath}/verify-otp"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <input type="hidden" name="action" value="resend">

    <button type="submit">Gửi lại OTP</button>

</form>

</body>
</html>