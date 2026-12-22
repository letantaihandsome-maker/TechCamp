package com.techcamp.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
            "jdbc:postgresql://localhost:5432/techcamp";

    public static Connection getConnection()
            throws SQLException {

        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                    "Khong tim thay PostgreSQL JDBC Driver", e
            );
        }

        return DriverManager.getConnection(
                URL,
                System.getenv("DB_USER"),
                System.getenv("DB_PASSWORD")
        );
    }
}
