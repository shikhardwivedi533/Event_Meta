package com.eventmeta.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.net.URLEncoder;
import java.nio.file.*;
import java.sql.*;
import java.util.UUID;

@WebServlet("/UpdateEventServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1MB
    maxFileSize = 1024 * 1024 * 5,    // 5MB
    maxRequestSize = 1024 * 1024 * 10 // 10MB
)
public class update extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIR = "uploads";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");
        
        String eventId = request.getParameter("id");
        String eventName = request.getParameter("event_name");
        String city = request.getParameter("city");
        String venue = request.getParameter("venue");
        String eventDate = request.getParameter("event_date");
        String showIn = request.getParameter("show_in");
        String showOut = request.getParameter("show_out");
        String ticketPrice = request.getParameter("ticket_price");
        Part filePart = request.getPart("poster");
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Database connection
            String url = "jdbc:mysql://localhost:3306/eventmeta_pro";
            String user = "root";
            String password = "root";
            conn = DriverManager.getConnection(url, user, password);
            
            // Get existing poster
            String existingPoster = null;
            String selectSql = "SELECT poster FROM events WHERE id = ?";
            pstmt = conn.prepareStatement(selectSql);
            pstmt.setInt(1, Integer.parseInt(eventId));
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                existingPoster = rs.getString("poster");
            }
            rs.close();
            pstmt.close();
            
            // Handle file upload
            String fileName = existingPoster;
            
            if (filePart != null && filePart.getSize() > 0) {
                // Get file name
                String submittedFileName = Paths.get(filePart.getSubmittedFileName())
                                               .getFileName().toString();
                
                // Generate unique file name
                String fileExtension = "";
                int dotIndex = submittedFileName.lastIndexOf('.');
                if (dotIndex > 0) {
                    fileExtension = submittedFileName.substring(dotIndex);
                }
                
                fileName = UUID.randomUUID().toString() + fileExtension;
                
                // Create upload directory if it doesn't exist
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                
                // Save file
                Path filePath = Paths.get(uploadPath + File.separator + fileName);
                try (InputStream input = filePart.getInputStream()) {
                    Files.copy(input, filePath, StandardCopyOption.REPLACE_EXISTING);
                }
                
                // Delete old file if exists and is not the same
                if (existingPoster != null && !existingPoster.isEmpty() && 
                    !existingPoster.equals(fileName)) {
                    Path oldFilePath = Paths.get(uploadPath + File.separator + existingPoster);
                    try {
                        Files.deleteIfExists(oldFilePath);
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
            
            // Prepare SQL statement
            String updateSql;
            if (filePart != null && filePart.getSize() > 0) {
                updateSql = "UPDATE events SET event_name=?, city=?, venue=?, event_date=?, " +
                           "show_in=?, show_out=?, ticket_price=?, poster=? WHERE id=?";
            } else {
                updateSql = "UPDATE events SET event_name=?, city=?, venue=?, event_date=?, " +
                           "show_in=?, show_out=?, ticket_price=? WHERE id=?";
            }
            
            pstmt = conn.prepareStatement(updateSql);
            
            int paramIndex = 1;
            pstmt.setString(paramIndex++, eventName);
            pstmt.setString(paramIndex++, city);
            pstmt.setString(paramIndex++, venue);
            pstmt.setString(paramIndex++, eventDate);
            pstmt.setString(paramIndex++, showIn);
            pstmt.setString(paramIndex++, showOut);
            pstmt.setDouble(paramIndex++, Double.parseDouble(ticketPrice));
            
            if (filePart != null && filePart.getSize() > 0) {
                pstmt.setString(paramIndex++, fileName);
            }
            
            pstmt.setInt(paramIndex, Integer.parseInt(eventId));
            
            int rowsAffected = pstmt.executeUpdate();
            
            if (rowsAffected > 0) {
                response.sendRedirect("manageevent.html?success=Event updated successfully");
            } else {
                response.sendRedirect("manageevent.html?error=Failed to update event");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("manageevent.html?error=" + 
                URLEncoder.encode("Error: " + e.getMessage(), "UTF-8"));
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}