<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quên mật khẩu - TechCamp</title>
</head>
<body>

<h1>Quên mật khẩu</h1>

<c:if test="${not empty error}">
    <p style="color:red">
        <c:out value="${error}"/>
    </p>
</c:if>

<form action="${pageContext.request.contextPath}/forgot-password"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <label>Email đã đăng ký:</label>

    <input type="email" name="email"
           maxlength="255" required>

    <button type="submit">Gửi mã OTP</button>

</form>

<a href="${pageContext.request.contextPath}/login">
    Quay lại đăng nhập
</a>

</body>
</html>