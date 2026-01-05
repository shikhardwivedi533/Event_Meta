import java.io.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.sql.*;
import java.io.File;

@WebServlet("/deleat")
public class deleat extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            // Get event ID from request
            String eventIdStr = request.getParameter("eventId");
            if (eventIdStr == null || eventIdStr.trim().isEmpty()) {
                request.setAttribute("error", "No event ID provided!");
                forwardToPage(request, response);
                return;
            }
            
            int eventId = Integer.parseInt(eventIdStr);
            
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to database

            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
            
            // First, get the poster filename to delete from server
            String selectSql = "SELECT poster FROM events WHERE id = ?";
            pstmt = conn.prepareStatement(selectSql);
            pstmt.setInt(1, eventId);
            ResultSet rs = pstmt.executeQuery();
            
            String posterFilename = null;
            if (rs.next()) {
                posterFilename = rs.getString("poster");
            }
            rs.close();
            pstmt.close();
            
            // Delete the event from database
            String deleteSql = "DELETE FROM events WHERE id = ?";
            pstmt = conn.prepareStatement(deleteSql);
            pstmt.setInt(1, eventId);
            
            int rowsDeleted = pstmt.executeUpdate();
            
            if (rowsDeleted > 0) {
                // Delete the poster file from server if it exists
                if (posterFilename != null && !posterFilename.trim().isEmpty()) {
                    deletePosterFile(request, posterFilename);
                }
                
                request.setAttribute("success", "Event deleted successfully!");
            } else {
                request.setAttribute("error", "Event not found or already deleted!");
            }
            
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("error", "Invalid event ID format!");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database driver not found!");
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
        } finally {
            // Close resources
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        
        forwardToPage(request, response);
    }
    
    private void deletePosterFile(HttpServletRequest request, String posterFilename) {
        try {
            // Get the real path of the uploads directory
            String appPath = request.getServletContext().getRealPath("");
            if (appPath == null) {
                appPath = System.getProperty("user.dir");
            }
            
            String uploadPath = appPath + File.separator + "uploads";
            
            // Create uploads directory if it doesn't exist
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdir();
            }
            
            File file = new File(uploadPath, posterFilename);
            if (file.exists()) {
                if (file.delete()) {
                    System.out.println("Deleted poster file: " + file.getAbsolutePath());
                } else {
                    System.err.println("Failed to delete poster file: " + file.getAbsolutePath());
                }
            } else {
                System.err.println("Poster file not found: " + file.getAbsolutePath());
            }
        } catch (Exception e) {
            System.err.println("Error deleting poster file: " + e.getMessage());
            // Don't fail the whole operation if file deletion fails
        }
    }
    
    private void forwardToPage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("fetchevent.jsp");
        dispatcher.forward(request, response);
    }
    
    // Also handle GET requests (for safety)
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setAttribute("error", "Invalid request method. Use POST for deletion.");
        forwardToPage(request, response);
    }
}