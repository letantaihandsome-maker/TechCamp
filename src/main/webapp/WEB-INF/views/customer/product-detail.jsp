<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>
        <c:out value="${chiTiet.sanPham.tenVi}"/>
        - TechCamp
    </title>
</head>
<body>

    <fmt:setLocale value="vi_VN"/>

    <a href="${pageContext.request.contextPath}/home">
        Quay lại trang chủ
    </a>

    <h1>
        <c:out value="${chiTiet.sanPham.tenVi}"/>
    </h1>

    <p>
        Danh mục:
        <c:out value="${chiTiet.sanPham.tenDanhMuc}"/>
    </p>

    <h2>Giá thuê</h2>

    <p>
        Giá thuê/ngày:
        <fmt:formatNumber
                value="${chiTiet.sanPham.donGiaNgay}"/> đ
    </p>

    <p>
        Giá thuê/tuần:
        <fmt:formatNumber
                value="${chiTiet.sanPham.donGiaTuan}"/> đ
    </p>

    <p>
        Tiền cọc:
        <fmt:formatNumber
                value="${chiTiet.sanPham.tienCoc}"/> đ
    </p>

    <h2>Tình trạng thiết bị</h2>

    <p>Tổng thiết bị: ${chiTiet.tongThietBi}</p>

    <p>Đang sẵn sàng: ${chiTiet.soThietBiSanSang}</p>

    <c:choose>

        <c:when test="${chiTiet.soThietBiSanSang > 0}">
            <p style="color:green">Có thiết bị sẵn sàng</p>
        </c:when>

        <c:otherwise>
            <p style="color:red">Chưa có thiết bị sẵn sàng</p>
        </c:otherwise>

    </c:choose>

    <h2>Mô tả sản phẩm</h2>

    <hr>

    <h2>Chọn thời gian thuê</h2>

    <c:if test="${not empty error}">
        <p style="color:red">
            <c:out value="${error}"/>
        </p>
    </c:if>

    <form action="${pageContext.request.contextPath}/product"
          method="GET">

        <input type="hidden" name="slug"
               value="<c:out value='${chiTiet.sanPham.slugVi}'/>">

        <label>Ngày giờ nhận thiết bị:</label>

        <input type="datetime-local"
               name="nhan"
               value="<c:out value='${nhan}'/>"
               required>

        <br><br>

        <label>Ngày giờ trả thiết bị:</label>

        <input type="datetime-local"
               name="tra"
               value="<c:out value='${tra}'/>"
               required>

        <br><br>

        <label>Số lượng:</label>

        <input type="number"
               name="soLuong"
               min="1"
               max="100"
               value="<c:out value='${soLuong}'/>"
               required>

        <br><br>

        <button type="submit">
            Kiểm tra lịch và tính tiền
        </button>

    </form>

    <c:if test="${not empty baoGia}">

        <h2>Báo giá thuê dự kiến</h2>

        <table border="1" cellpadding="10">

            <tr>
                <td>Số ngày thuê</td>
                <td>${baoGia.soNgayThue} ngày</td>
            </tr>

            <tr>
                <td>Số thiết bị trống</td>
                <td>${baoGia.soThietBiTrong}</td>
            </tr>

            <tr>
                <td>Tiền thuê</td>
                <td>
                    <fmt:formatNumber
                        value="${baoGia.tienThue}"/> đ
                </td>
            </tr>

            <tr>
                <td>Tiền cọc</td>
                <td>
                    <fmt:formatNumber
                        value="${baoGia.tienCoc}"/> đ
                </td>
            </tr>

            <tr>
                <td><strong>Tổng dự kiến</strong></td>
                <td>
                    <strong>
                        <fmt:formatNumber
                            value="${baoGia.tongDuKien}"/> đ
                    </strong>
                </td>
            </tr>

        </table>

        <c:choose>

            <c:when test="${duThietBi}">

                <p style="color:green">
                    Đủ thiết bị cho thời gian đã chọn!
                </p>

                <form action="${pageContext.request.contextPath}/cart"
                      method="POST">

                    <input type="hidden" name="action" value="add">

                    <input type="hidden" name="csrfToken"
                           value="${sessionScope.csrfToken}">

                    <input type="hidden" name="slug"
                           value="<c:out value='${chiTiet.sanPham.slugVi}'/>">

                    <input type="hidden" name="nhan"
                           value="<c:out value='${nhan}'/>">

                    <input type="hidden" name="tra"
                           value="<c:out value='${tra}'/>">

                    <input type="hidden" name="soLuong"
                           value="<c:out value='${soLuong}'/>">

                    <button type="submit">
                        Thêm vào giỏ hàng
                    </button>

                </form>

            </c:when>

            <c:otherwise>
                <p style="color:red">
                    Không đủ thiết bị trong thời gian này.
                    Vui lòng đổi ngày hoặc giảm số lượng.
                </p>
            </c:otherwise>

        </c:choose>

        <p>Báo giá chưa bao gồm các khoản phụ thu
            và chưa giữ chỗ thiết bị.</p>

    </c:if>

    <hr>

    <c:out value="${chiTiet.moTa}"
           default="Đang cập nhật"/>

    <h2>Thông số kỹ thuật</h2>

    <pre><c:out value="${chiTiet.thongSo}"
                default="Đang cập nhật"/></pre>

</body>
</html>