<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Giỏ hàng - TechCamp</title>
</head>
<body>

    <fmt:setLocale value="vi_VN"/>

    <h1>Giỏ hàng thuê thiết bị</h1>

    <a href="${pageContext.request.contextPath}/home">
        Tiếp tục chọn thiết bị
    </a>

    <c:if test="${not empty message}">
        <p><c:out value="${message}"/></p>
    </c:if>

    <c:choose>

        <c:when test="${empty items}">
            <p>Giỏ hàng đang trống!</p>
        </c:when>

        <c:otherwise>

            <table border="1" cellpadding="10">

                <tr>
                    <th>Sản phẩm</th>
                    <th>Thời gian nhận</th>
                    <th>Thời gian trả</th>
                    <th>Số lượng</th>
                    <th>Tiền thuê</th>
                    <th>Tiền cọc</th>
                    <th>Thao tác</th>
                </tr>

                <c:forEach var="item" items="${items}">

                    <tr>

                        <td>
                            <c:out value="${item.tenSanPham}"/>
                        </td>

                        <td>
                            <c:out value="${item.thoiGianNhan}"/>
                        </td>

                        <td>
                            <c:out value="${item.thoiGianTra}"/>
                        </td>

                        <td>${item.soLuong}</td>

                        <td>
                            <fmt:formatNumber
                                value="${item.tienThue}"/> đ
                        </td>

                        <td>
                            <fmt:formatNumber
                                value="${item.tienCoc}"/> đ
                        </td>

                        <td>

                            <form method="POST"
                                  action="${pageContext.request.contextPath}/cart">

                                <input type="hidden"
                                       name="action"
                                       value="remove">

                                <input type="hidden"
                                       name="csrfToken"
                                       value="${sessionScope.csrfToken}">

                                <input type="hidden"
                                       name="id"
                                       value="${item.mauSanPhamId}">

                                <button type="submit">Xóa</button>

                            </form>

                        </td>

                    </tr>

                </c:forEach>

            </table>

            <h2>Tổng kết giỏ hàng</h2>

            <p>Tiền thuê:
                <fmt:formatNumber value="${tongTienThue}"/> đ
            </p>

            <p>Tiền cọc:
                <fmt:formatNumber value="${tongTienCoc}"/> đ
            </p>

            <h3>
                Tổng dự kiến:
                <fmt:formatNumber value="${tongThanhToan}"/> đ
            </h3>

            <form action="${pageContext.request.contextPath}/cart"
                  method="POST">

                <input type="hidden"
                       name="action"
                       value="clear">

                <input type="hidden"
                       name="csrfToken"
                       value="${sessionScope.csrfToken}">

                <button type="submit">
                    Xóa toàn bộ giỏ hàng
                </button>

            </form>

        </c:otherwise>

    </c:choose>

</body>
</html>