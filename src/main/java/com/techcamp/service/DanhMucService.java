package com.techcamp.service;

import com.techcamp.dao.DanhMucDAO;
import com.techcamp.model.DanhMuc;

import java.sql.SQLException;
import java.util.List;

public class DanhMucService {

    private final DanhMucDAO danhMucDAO =
            new DanhMucDAO();

    public List<DanhMuc> getAll()
            throws SQLException {

        return danhMucDAO.findAll();
    }
}