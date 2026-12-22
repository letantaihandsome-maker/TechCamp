<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<h1>Đăng nhập thành công!</h1>

<h2>
    Xin chào,
    <c:out value="${sessionScope.taiKhoan.hoTen}"/>
</h2>

<p>
    Vai trò:
    <c:out value="${sessionScope.taiKhoan.loaiTaiKhoan}"/>
</p>

<form action="${pageContext.request.contextPath}/logout"
      method="POST">

    <input type="hidden" name="csrfToken"
           value="${sessionScope.csrfToken}">

    <button type="submit">Đăng xuất</button>
</form>