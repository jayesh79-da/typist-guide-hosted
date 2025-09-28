<%@ page import="java.sql.*" %>
<%@ page import="java.util.Random" %>
<%@ page session="true" %>
<%
    // --- CAPTCHA GENERATION ---
    final int CAPTCHA_LENGTH = 6;
    final String CAPTCHA_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    final String CAPTCHA_SESSION_KEY = "captcha_text";

    // Generate a fresh captcha if not already in session or if refresh requested
    if (session.getAttribute(CAPTCHA_SESSION_KEY) == null || "refresh".equals(request.getParameter("captcha"))) {
        Random rand = new Random();
        StringBuilder sb = new StringBuilder(CAPTCHA_LENGTH);
        for (int i = 0; i < CAPTCHA_LENGTH; i++) {
            sb.append(CAPTCHA_CHARS.charAt(rand.nextInt(CAPTCHA_CHARS.length())));
        }
        session.setAttribute(CAPTCHA_SESSION_KEY, sb.toString());
    }

    // --- LOGIN VALIDATION ---
    String error = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String captchaInput = request.getParameter("captchaInput");
        String storedCaptcha = (String) session.getAttribute(CAPTCHA_SESSION_KEY);

        // Step 1: Validate Captcha
        if (captchaInput == null || storedCaptcha == null || !captchaInput.equalsIgnoreCase(storedCaptcha)) {
            error = "Invalid CAPTCHA code!";
        } else {
            // Captcha valid → check DB
            session.removeAttribute(CAPTCHA_SESSION_KEY); // one-time captcha use

            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(
                    "jdbc:mysql://mysql17.paris1.alwaysdata.com:3306/typist-guide_users_db",
                    "426056",
                    "Jayesh@123"
                );

                ps = con.prepareStatement("SELECT username FROM users WHERE username=? AND password=?");
                ps.setString(1, username);
                ps.setString(2, password);  
                rs = ps.executeQuery();

                if (rs.next()) {
                    session.setAttribute("username", username);
                    response.sendRedirect("start_option.html");
                    return;
                } else {
                    error = "Invalid username or password!";
                }

            } catch (Exception e) {
                error = "Database error: " + e.getMessage();
            } finally {
                if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
                if (ps != null) try { ps.close(); } catch (SQLException ignore) {}
                if (con != null) try { con.close(); } catch (SQLException ignore) {}
            }
        }
    }

// Handle AJAX captcha refresh
if ("refresh".equals(request.getParameter("ajax"))) {
    Random rand = new Random();
    StringBuilder sb = new StringBuilder(CAPTCHA_LENGTH);
    for (int i = 0; i < CAPTCHA_LENGTH; i++) {
        sb.append(CAPTCHA_CHARS.charAt(rand.nextInt(CAPTCHA_CHARS.length())));
    }
    String newCaptcha = sb.toString();
    session.setAttribute(CAPTCHA_SESSION_KEY, newCaptcha);
    out.print(newCaptcha);
    return; 
}



%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TYPIST GUIDE - Login</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
    <link rel="icon" href="ty.png" type="image/png">
    <style>
        .captcha-box { display: flex; align-items: center; gap: 10px; }
        .refresh-btn {
            height: 44px; width: 44px;
            border: none; background: #f3f3f3;
            cursor: pointer; font-size: 20px;
        }
    </style>
</head>
<body>
    <div class="typing-container">
        <h1 class="typing-effect">TYPIST GUIDE</h1>
        <h5>A open-source platform that makes a learner expertise.</h5>
    </div>

    <div class="login-container">
        <form method="POST" class="login-form">
            <h2>Login</h2>

            <div class="input-group">
                <label for="username">Username:</label>
                <input type="text" id="username" name="username" placeholder="Enter your username" required>
            </div>

            <div class="input-group">
                <label for="password">Password:</label>
                <input type="password" id="password" name="password" placeholder="Enter your password" required>
            </div>

<div class="input-group">
    <label>CAPTCHA:</label>
    <div class="captcha-box">
        <span id="captchaText" style="font-family: monospace; font-size: 22px; font-weight: bold; letter-spacing: 3px; background:#f3f4f6; padding:5px 10px; border:1px solid #ccc;">
            <%= session.getAttribute(CAPTCHA_SESSION_KEY) %>
        </span>
        <!-- Image button -->
        <button type="button" class="refresh-btn" onclick="refreshCaptcha()">
            <img src="refresh.png" alt="Refresh CAPTCHA" style="height:24px; width:24px;">
        </button>
    </div>
    <input type="text" id="captchaInput" name="captchaInput" placeholder="Enter CAPTCHA code" required style="margin-top: 5px;">
</div>


            <button type="submit" class="login-btn">Login</button>
            <div class="signup-link">
                <p>Don't have an account? <a href="signup.html" target="_blank">Sign up</a></p>
            </div>

            <% if (!error.isEmpty()) { %>
                <div id="error-message" style="color: red; margin-top: 10px;"><%= error %></div>
            <% } %>
        </form>
    </div>
    
    
    <script>
    function refreshCaptcha() {
        fetch("login.jsp?ajax=refresh")
            .then(response => response.text())
            .then(data => {
                document.getElementById("captchaText").innerText = data.trim();
            })
            .catch(err => console.error("Error refreshing captcha:", err));
    }
    </script>

    
    
</body>
</html>
