<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đặt lại mật khẩu - TechCamp</title>
</head>
<body>

<h1>Đặt lại mật khẩu</h1>

<c:if test="${not empty error}">
    <p style="color:red">
        <c:out value="${error}"/>
    </p>
</c:if>

<form action="${pageContext.request.contextPath}/reset-password"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <label>Mật khẩu mới:</label>
    <input type="password" name="password"
           minlength="12"
           autocomplete="new-password"
           required>

    <br><br>

    <label>Xác nhận mật khẩu:</label>
    <input type="password" name="confirmPassword"
           minlength="12"
           autocomplete="new-password"
           required>

    <br><br>

    <button type="submit">Đổi mật khẩu</button>

</form>

<a href="${pageContext.request.contextPath}/forgot-password">
    Yêu cầu mã OTP mới
</a>

</body>
</html>