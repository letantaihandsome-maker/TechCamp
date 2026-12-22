<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title><c:out value="${title}"/></title>
</head>
<body>

    <h1>Chào mừng đến với TechCamp</h1>
    <p>Website cho thuê thiết bị công nghệ</p>

    <!-- Điều hướng -->
    <nav>

        <a href="${pageContext.request.contextPath}/home">
            Trang chủ
        </a>

        |

        <a href="${pageContext.request.contextPath}/cart">
            Giỏ hàng của tôi
        </a>

        |

        <c:choose>

            <c:when test="${empty sessionScope.taiKhoan}">

                <a href="${pageContext.request.contextPath}/login">
                    Đăng nhập
                </a>

                |

                <a href="${pageContext.request.contextPath}/register">
                    Đăng ký
                </a>

            </c:when>

            <c:otherwise>

                Xin chào,
                <c:out value="${sessionScope.taiKhoan.hoTen}"/>

                <form action="${pageContext.request.contextPath}/logout"
                      method="POST"
                      style="display:inline">

                    <input type="hidden" name="csrfToken"
                           value="${sessionScope.csrfToken}">

                    <button type="submit">Đăng xuất</button>

                </form>

            </c:otherwise>

        </c:choose>

    </nav>

    <hr>

    <!-- Danh mục sản phẩm -->
    <h2>Danh mục sản phẩm</h2>

    <ul>
        <c:forEach var="dm" items="${danhSachDanhMuc}">
            <li>
                <c:out value="${dm.tenVi}"/>
            </li>
        </c:forEach>
    </ul>

    <!-- Danh sách sản phẩm -->
    <h2>Thiết bị cho thuê</h2>

    <form action="${pageContext.request.contextPath}/home"
          method="GET">

        <input type="search"
               name="tuKhoa"
               placeholder="Tìm kiếm thiết bị..."
               value="<c:out value='${tuKhoa}'/>">

        <select name="danhMucId">

            <option value="">Tất cả danh mục</option>

            <c:forEach var="dm" items="${danhSachDanhMuc}">

                <option value="${dm.id}"
                    ${dm.id eq danhMucId ? 'selected' : ''}>

                    <c:out value="${dm.tenVi}"/>

                </option>

            </c:forEach>

        </select>

        <input type="number"
               name="giaMin"
               placeholder="Giá thấp nhất"
               min="0"
               step="1"
               value="<c:out value='${giaMin}'/>">

        <input type="number"
               name="giaMax"
               placeholder="Giá cao nhất"
               min="0"
               step="1"
               value="<c:out value='${giaMax}'/>">

        <button type="submit">Tìm kiếm</button>

        <a href="${pageContext.request.contextPath}/home">
            Đặt lại
        </a>

    </form>

    <c:if test="${not empty error}">
        <p style="color:red">
            <c:out value="${error}"/>
        </p>
    </c:if>

    <br>

    <fmt:setLocale value="vi_VN"/>

    <table border="1" cellpadding="10">

        <thead>
            <tr>
                <th>STT</th>
                <th>Tên sản phẩm</th>
                <th>Danh mục</th>
                <th>Giá thuê/ngày</th>
                <th>Giá thuê/tuần</th>
                <th>Tiền cọc</th>
            </tr>
        </thead>

        <tbody>

            <c:forEach var="sp" items="${danhSachSanPham}"
                       varStatus="status">

                <tr>
                    <td>${status.count}</td>

                    <td>

                        <c:url var="productUrl" value="/product">
                            <c:param name="slug" value="${sp.slugVi}"/>
                        </c:url>

                        <a href="<c:out value='${productUrl}'/>">
                            <c:out value="${sp.tenVi}"/>
                        </a>

                    </td>

                    <td>
                        <c:out value="${sp.tenDanhMuc}"/>
                    </td>

                    <td>
                        <fmt:formatNumber value="${sp.donGiaNgay}"/>
                        đ
                    </td>

                    <td>
                        <fmt:formatNumber value="${sp.donGiaTuan}"/>
                        đ
                    </td>

                    <td>
                        <fmt:formatNumber value="${sp.tienCoc}"/>
                        đ
                    </td>
                </tr>

            </c:forEach>

            <c:if test="${empty danhSachSanPham}">
                <tr>
                    <td colspan="6">
                        Chưa có sản phẩm.
                    </td>
                </tr>
            </c:if>

        </tbody>

    </table>

</body>
</html>