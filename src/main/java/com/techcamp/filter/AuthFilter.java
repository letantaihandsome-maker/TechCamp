
package com.techcamp.filter;

import com.techcamp.model.LoaiTaiKhoan;
import com.techcamp.model.TaiKhoan;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebFilter(urlPatterns = {
        "/dashboard",
        "/admin/*",
        "/employee/*",
        "/owner/*",
        "/customer/*"
})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req,
                         ServletResponse res,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request =
                (HttpServletRequest) req;

        HttpServletResponse response =
                (HttpServletResponse) res;

        HttpSession session = request.getSession(false);

        String path = request.getServletPath();

        // Kiểm tra đăng nhập
        if (session == null ||
                !(session.getAttribute("taiKhoan") instanceof TaiKhoan)) {

            String loginPath =
                    thuocNhom(path, "/admin")
                            || thuocNhom(path, "/employee")
                            || thuocNhom(path, "/owner")
                            ? "/internal/login" : "/login";

            response.sendRedirect(
                    request.getContextPath() + loginPath
            );
            return;
        }

        TaiKhoan tk =
                (TaiKhoan) session.getAttribute("taiKhoan");

        LoaiTaiKhoan role = tk.getLoaiTaiKhoan();

        // Kiểm tra phân quyền
        boolean allowed =
                "/dashboard".equals(path)

                        || (thuocNhom(path, "/admin")
                        && role == LoaiTaiKhoan.ADMIN)

                        || (thuocNhom(path, "/employee")
                        && role == LoaiTaiKhoan.NHAN_VIEN)

                        || (thuocNhom(path, "/owner")
                        && role == LoaiTaiKhoan.CHU_CUA_HANG)

                        || (thuocNhom(path, "/customer")
                        && role == LoaiTaiKhoan.KHACH_HANG);

        if (!allowed) {
            response.sendError(403,
                    "Ban khong co quyen truy cap!");
            return;
        }

        chain.doFilter(req, res);
    }

    private boolean thuocNhom(String path, String prefix) {
        return path.equals(prefix)
                || path.startsWith(prefix + "/");
    }
}
