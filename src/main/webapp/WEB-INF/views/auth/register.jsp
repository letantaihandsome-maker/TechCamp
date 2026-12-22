<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký - TechCamp</title>
</head>
<body>

<h1>Đăng ký tài khoản TechCamp</h1>

<c:if test="${not empty error}">
    <p style="color: red">
        <c:out value="${error}"/>
    </p>
</c:if>

<form action="${pageContext.request.contextPath}/register"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <label>Họ và tên:</label>
    <input type="text" name="hoTen"
           maxlength="150" required>
    <br><br>

    <label>Email:</label>
    <input type="email" name="email"
           maxlength="255" required>
    <br><br>

    <label>Số điện thoại:</label>
    <input type="tel" name="soDienThoai"
           maxlength="20" required>
    <br><br>

    <label>Mật khẩu:</label>
    <input type="password" name="password"
           minlength="12" required>
    <br><br>

    <label>Xác nhận mật khẩu:</label>
    <input type="password" name="confirmPassword"
           minlength="12" required>
    <br><br>

    <button type="submit">Đăng ký</button>

</form>

<p>
    Đã có tài khoản?
    <a href="${pageContext.request.contextPath}/login">
        Đăng nhập
    </a>
</p>

</body>
</html>