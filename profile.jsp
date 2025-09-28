<%@ page import="java.sql.*,java.util.*" %>
<%@ page import="java.util.Properties, java.io.InputStream" %>

<%@ page contentType="text/html;charset=UTF-8" session="true" %>
<%
    String username = (String) session.getAttribute("username");
    String email = (String) session.getAttribute("email");
    String photo = (String) session.getAttribute("photo");
    String error = "";
    int userId = -1;

    if (username == null) {
        response.sendRedirect("index.html");
        return;
    }

    List<String[]> scoreList = new ArrayList<>();

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
       Connection con = DriverManager.getConnection(
    "jdbc:mysql://mysql17.paris1.alwaysdata.com:3306/typist-guide_users_db",
    "426056",
    "Jayesh@123"
);
;

        // Get user details including id, email, photo
        PreparedStatement userPs = con.prepareStatement("SELECT id, email, photo FROM users WHERE username = ?");
        userPs.setString(1, username);
        ResultSet userRs = userPs.executeQuery();
        if (userRs.next()) {
            userId = userRs.getInt("id");
            email = userRs.getString("email");
            photo = userRs.getString("photo");
            session.setAttribute("username", userRs.getString("username"));
            session.setAttribute("email", userRs.getString("email"));
	    session.setAttribute("photo",userRs.getString("photo"));
            }

        PreparedStatement ps = con.prepareStatement("SELECT category, score FROM scores WHERE username = ?");
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            String category = rs.getString("category");
            int score = rs.getInt("score");
            scoreList.add(new String[]{category, String.valueOf(score)});
        }

        con.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>User Profile</title>
    <link rel="icon" href="ty.png" type="image/png">
    <script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>
    <script>
      google.charts.load('current', {'packages':['corechart']});
      google.charts.setOnLoadCallback(drawChart);

      function drawChart() {
        var data = google.visualization.arrayToDataTable([
          ['Typing Menu', 'Score'],
          <% for (String[] s : scoreList) { %>
            ['<%= s[0] %>', <%= s[1] %>],
          <% } %>
        ]);

        var options = {
          title: 'Typing Scores (3D View)',
          is3D: true,
          pieSliceText: 'percentage',
          legend: { position: 'right', textStyle: { fontSize: 14 } },
          backgroundColor: 'transparent'
        };

        var chart = new google.visualization.PieChart(document.getElementById('piechart'));
        chart.draw(data, options);
      }
    </script>
    <style>
        body {
            margin: 0;
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(to right, #d0f0f7, #f9e3d3);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: flex-start;
            padding: 40px 20px;
        }

        .profile-container {
            background: #ffffff;
            border-radius: 20px;
            padding: 30px;
            display: flex;
            flex-wrap: wrap;
            width: 100%;
            max-width: 1100px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.1);
        }

        .left-section {
            flex: 1 1 300px;
            max-width: 350px;
            text-align: center;
            border-right: 2px solid #e0e0e0;
            padding: 20px;
        }

        .right-section {
            flex: 2 1 600px;
            padding: 30px;
        }

        .profile-pic {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            object-fit: cover;
            border: 5px solid #00bfa5;
            margin-bottom: 20px;
            box-shadow: 0 6px 20px rgba(0, 191, 165, 0.3);
        }

        .user-info p {
            font-size: 18px;
            color: #333;
            margin: 8px 0;
        }

        .user-info strong {
            color: #00796b;
        }

        .login-btn {
            margin-top: 25px;
            padding: 12px 28px;
            background-color: #00796b;
            color: white;
            font-size: 16px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(0, 121, 107, 0.2);
        }

        .login-btn:hover {
            background-color: #004d40;
            transform: scale(1.05);
        }

        #piechart {
            width: 100%;
            height: 400px;
        }

        h3 {
            color: #333;
            font-size: 24px;
            margin-bottom: 10px;
        }

        @media (max-width: 768px) {
            .profile-container {
                flex-direction: column;
                align-items: center;
            }

            .left-section {
                border-right: none;
                border-bottom: 2px solid #e0e0e0;
                padding-bottom: 30px;
                margin-bottom: 30px;
            }

            .right-section {
                padding: 20px;
            }
        }
        
       .back-button {
           margin-top: 20px;
           padding: 12px 28px;
           background-color: #333;
           color: white;
           font-size: 16px;
           border: none;
           border-radius: 8px;
           cursor: pointer;
           transition: all 0.3s ease;
           box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
       }

    }
    </style>
</head>
<body>
<div class="profile-container">
    <div class="left-section">
        <img src="uploads/<%= (photo != null && !photo.isEmpty()) ? photo : "default.png" %>" class="profile-pic" alt="Profile Photo">
        <div class="user-info">
            <p><strong>ID:</strong> <%= userId %></p>
            <p><strong>Username:</strong> <%= username %></p>
            <p><strong>Email:</strong> <%= email %></p>
        </div>
       
            <button class="back-button" onclick="window.history.back()">Back to Dashboard</button>
        </a>
    </div>
   
</div>
</body>
</html>
