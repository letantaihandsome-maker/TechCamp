<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập - TechCamp</title>
</head>
<body>

    <h1>Đăng nhập TechCamp</h1>

    <c:if test="${not empty error}">
        <p style="color: red">
            <c:out value="${error}"/>
        </p>
    </c:if>

    <form action="${pageContext.request.contextPath}${loginPath}"
          method="POST">

        <input type="hidden" name="csrfToken"
               value="${sessionScope.csrfToken}">

        <label for="email">Email:</label>
        <input type="email" id="email" name="email"
               autocomplete="username" required>

        <br><br>

        <label for="password">Mật khẩu:</label>

        <input type="password"
               id="password"
               name="password"
               autocomplete="current-password"
               required>

        <button type="button"
                aria-pressed="false"
                onclick="togglePassword('password', this)">
            Hiện
        </button>

        <br><br>

        <c:if test="${loginPath eq '/login'}">
            <a href="${pageContext.request.contextPath}/forgot-password">
                Quên mật khẩu?
            </a>
            <br><br>
        </c:if>

        <button type="submit">Đăng nhập</button>

    </form>

    <c:if test="${loginPath eq '/login'}">
        <p>
            Chưa có tài khoản?
            <a href="${pageContext.request.contextPath}/register">
                Đăng ký ngay
            </a>
        </p>
    </c:if>

    <!-- Liên kết JavaScript -->
    <script src="${pageContext.request.contextPath}/assets/js/auth.js">
    </script>

</body>
</html>