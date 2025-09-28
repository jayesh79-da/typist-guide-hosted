<%@ page import="java.io.*, java.sql.*, java.util.*, org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*, org.apache.commons.io.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String username = "";
    String email = "";
    String password = "";
    String photoName = "";

    boolean isMultipart = ServletFileUpload.isMultipartContent(request);
    if (isMultipart) {
        DiskFileItemFactory factory = new DiskFileItemFactory();
        ServletFileUpload upload = new ServletFileUpload(factory);

        try {
            List<FileItem> items = upload.parseRequest(request);
            String savePath = application.getRealPath("/") + "uploads";
            File uploadDir = new File(savePath);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            for (FileItem item : items) {
                if (item.isFormField()) {
                    String fieldName = item.getFieldName();
                    String fieldValue = item.getString();

                    if (fieldName.equals("username")) username = fieldValue;
                    if (fieldName.equals("email")) email = fieldValue;
                    if (fieldName.equals("password")) password = fieldValue;

                } else {
                    photoName = new File(item.getName()).getName();
                    if (!photoName.isEmpty()) {
                        File uploadedFile = new File(savePath + File.separator + photoName);
                        item.write(uploadedFile);
                    }
                }
            }

            
           Properties props = new Properties();
	   InputStream input = application.getResourceAsStream("/WEB-INF/dbconfig.properties");
	   props.load(input);
	   
	   String url = props.getProperty("db.url");
	   String user = props.getProperty("db.username");
	   String pass = props.getProperty("db.password");
	   
	   Class.forName("com.mysql.cj.jdbc.Driver");
	   Connection con = DriverManager.getConnection(url, user, pass);

            PreparedStatement check = con.prepareStatement("SELECT * FROM users WHERE username = ? OR email = ?");
            check.setString(1, username);
            check.setString(2, email);
            ResultSet rs = check.executeQuery();

            if (rs.next()) {
                response.sendRedirect("signup.html?success=exists");
            } else {
                PreparedStatement ps = con.prepareStatement("INSERT INTO users(username, email, password, photo) VALUES (?, ?, ?, ?)");
                ps.setString(1, username);
                ps.setString(2, email);
                ps.setString(3, password);
                ps.setString(4, photoName);
                ps.executeUpdate();
                response.sendRedirect("login.jsp?success=true");
            }

            con.close();
        } catch (Exception e) {
            out.println("Error: " + e.getMessage());
        }
    } else {
        out.println("? Error: Form is not multipart/form-data.");
    }
%>
