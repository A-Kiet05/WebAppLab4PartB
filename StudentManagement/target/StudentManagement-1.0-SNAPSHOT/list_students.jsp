<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student List</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }
        h1 { color: #333; }
        .message {
            padding: 10px;
            margin-bottom: 20px;
            border-radius: 5px;
            display: flex;
            align-items: center;
        }
        .message strong {
            margin-right: 5px;
            font-size: 1.2em;
        }
        .success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        .error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        .btn {
            display: inline-block;
            padding: 10px 20px;
            margin-bottom: 20px;
            background-color: #007bff;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }
        .search-form {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }
        .search-form input[type="text"] {
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 5px;
            flex-grow: 1;
        }
        .search-form button {
            padding: 10px 15px;
            background-color: #28a745; 
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }
        .search-form button:hover {
            background-color: #1e7e34;
        }
        .search-form a.clear-btn {
            background-color: #6c757d; 
            padding: 10px 15px;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }
        
        /* Highlight Styling */
        .highlight {
            background-color: yellow; 
            font-weight: bold;
        }
        
        /* Table Styling */
        table {
            width: 100%;
            border-collapse: collapse;
            background-color: white;
        }
        th {
            background-color: #007bff;
            color: white;
            padding: 12px;
            text-align: left;
        }
        td {
            padding: 10px;
            border-bottom: 1px solid #ddd;
        }
        tr:hover { background-color: #f8f9fa; }
        .action-link {
            color: #007bff;
            text-decoration: none;
            margin-right: 10px;
        }
        .delete-link { color: #dc3545; }

        /* Pagination Styling */
        .pagination {
            margin-top: 20px;
            text-align: center;
        }
        .pagination a, .pagination strong {
            display: inline-block;
            padding: 8px 12px;
            margin: 0 4px;
            border: 1px solid #ccc;
            text-decoration: none;
            color: #007bff;
            border-radius: 4px;
        }
        .pagination strong.active-page {
            background-color: #007bff;
            color: white;
            border-color: #007bff;
        }
        .pagination a:hover {
            background-color: #f0f0f0;
        }

        /* Responsive Table */
        .table-responsive {
            overflow-x: auto;
        }

        /* Media Query cho màn hình nhỏ */
        @media (max-width: 768px) {
            table {
                font-size: 12px;
            }
            th, td {
                padding: 5px;
            }
            /* Ẩn các cột ít quan trọng hơn */
            td:nth-child(4), th:nth-child(4), /* Email */
            td:nth-child(6), th:nth-child(6)  /* Created At */
            {
                display: none;
            }
        }
    </style>
</head>
<body>
    <h1>📚 Student Management System</h1>
    
    <% 
       
        int recordsPerPage = 10;
        String pageParam = request.getParameter("page");
        int currentPage = 1;

        if (pageParam != null) {
            try {
                currentPage = Integer.parseInt(pageParam);
            } catch (NumberFormatException e) {
              
            }
        }
        if (currentPage < 1) {
            currentPage = 1;
        }

      
        int totalRecords = 0; 
        int totalPages = 0;
        
      
        String keyword = request.getParameter("keyword");
        String trimmedKeyword = (keyword != null) ? keyword.trim() : "";
        
        

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/student_management",
                "dut",
                "123321"
            );
            
           
            String countSql;
            if (!trimmedKeyword.isEmpty()) {
                countSql = "SELECT COUNT(*) FROM students WHERE full_name LIKE ? OR student_code LIKE ?";
                pstmt = conn.prepareStatement(countSql);
                String searchPattern = "%" + trimmedKeyword + "%";
                pstmt.setString(1, searchPattern);
                pstmt.setString(2, searchPattern);
            } else {
                countSql = "SELECT COUNT(*) FROM students";
                pstmt = conn.prepareStatement(countSql);
            }
            
            rs = pstmt.executeQuery();
            if (rs.next()) {
                totalRecords = rs.getInt(1);
            }
            
          
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            
           
            totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
            if (totalPages == 0) totalPages = 1; 

            
            if (currentPage > totalPages) {
                currentPage = totalPages;
            }
            int offset = (currentPage - 1) * recordsPerPage;

           
            String sql;
            
            if (!trimmedKeyword.isEmpty()) { 
                
                sql = "SELECT * FROM students WHERE full_name LIKE ? OR student_code LIKE ? ORDER BY id DESC LIMIT ? OFFSET ?";
                pstmt = conn.prepareStatement(sql);
                String searchPattern = "%" + trimmedKeyword + "%";
                pstmt.setString(1, searchPattern);
                pstmt.setString(2, searchPattern);
                pstmt.setInt(3, recordsPerPage);
                pstmt.setInt(4, offset);
                
                rs = pstmt.executeQuery();
                
            } else {
                
                sql = "SELECT * FROM students ORDER BY id DESC LIMIT ? OFFSET ?";
                pstmt = conn.prepareStatement(sql); 
                pstmt.setInt(1, recordsPerPage);
                pstmt.setInt(2, offset);
                rs = pstmt.executeQuery();
            }
    %>
    
    <form action="list_students.jsp" method="GET" class="search-form">
        <input type="text" name="keyword" placeholder="Search by name or code..." value="<%= keyword %>" />
        <button type="submit">🔍 Search</button>
        <a href="list_students.jsp" class="clear-btn">❌ Clear</a>
    </form>
    
    <hr/>
    
    <% if (request.getParameter("message") != null) { %>
        <div class="message success">
            <strong>✓</strong> <%= request.getParameter("message") %>
        </div>
    <% } %>
    
    <% if (request.getParameter("error") != null) { %>
        <div class="message error">
            <strong>✗</strong> <%= request.getParameter("error") %>
        </div>
    <% } %>
    
    <a href="add_students.jsp" class="btn">➕ Add New Student</a>
    
    <div class="table-responsive">
        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Student Code</th>
                    <th>Full Name</th>
                    <th>Email</th>
                    <th>Major</th>
                    <th>Created At</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
        <%
            // Kiểm tra kết quả
            if (!rs.isBeforeFirst() && !trimmedKeyword.isEmpty()) {
                 out.println("<tr><td colspan='7'>Not Found Student! <strong>" + trimmedKeyword + "</strong></td></tr>");
            } else if (!rs.isBeforeFirst() && trimmedKeyword.isEmpty()) {
                 out.println("<tr><td colspan='7'>No students found in the database.</td></tr>");
            }
            
            while (rs.next()) {
                int id = rs.getInt("id");
                String studentCode = rs.getString("student_code");
                String fullName = rs.getString("full_name");
                String email = rs.getString("email");
                String major = rs.getString("major");
                Timestamp createdAt = rs.getTimestamp("created_at");
                
                
        %>
                <tr>
                    <td><%= id %></td>
                    <td><%= studentCode %></td>
                     <td><%= fullName %></td>
                    <td><%= email != null ? email : "N/A" %></td>
                    <td><%= major != null ? major : "N/A" %></td>
                    <td><%= createdAt %></td>
                    <td>
                        <a href="edit_student.jsp?id=<%= id %>" class="action-link">✏️ Edit</a>
                        <a href="delete_student.jsp?id=<%= id %>" 
                            class="action-link delete-link"
                            onclick="return confirm('Are you sure?')">🗑️ Delete</a>
                    </td>
                </tr>
        <%
            } // end while
        } catch (ClassNotFoundException e) {
            out.println("<tr><td colspan='7'>Error: JDBC Driver not found!</td></tr>");
            e.printStackTrace();
        } catch (SQLException e) {
            out.println("<tr><td colspan='7'>Database Error: " + e.getMessage() + "</td></tr>");
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        %>
            </tbody>
        </table>
    </div>

    <div class="pagination">
        <% 
            
            String keywordForLink = (request.getParameter("keyword") != null) ? request.getParameter("keyword") : "";
            String searchParam = (!keywordForLink.isEmpty()) ? "&keyword=" + keywordForLink : "";
        %>
        
        <% if (currentPage > 1) { %>
            <a href="list_students.jsp?page=<%= currentPage - 1 %><%= searchParam %>">« Previous</a>
        <% } %>
        
        <% for (int i = 1; i <= totalPages; i++) { %>
            <% if (i == currentPage) { %>
                <strong class="active-page"><%= i %></strong>
            <% } else { %>
                <a href="list_students.jsp?page=<%= i %><%= searchParam %>"><%= i %></a>
            <% } %>
        <% } %>
        
        <% if (currentPage < totalPages) { %>
            <a href="list_students.jsp?page=<%= currentPage + 1 %><%= searchParam %>">Next »</a>
        <% } %>
    </div>

<script>
    
    setTimeout(function() {
        var messages = document.querySelectorAll('.message');
        messages.forEach(function(msg) {
            msg.style.display = 'none';
        });
    }, 3000); 
</script>
</body>
</html>