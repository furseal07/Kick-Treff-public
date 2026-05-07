<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String alertMsg = (String) request.getAttribute("alertMsg");
	String redirectUrl = (String) request.getAttribute("redirectUrl");
	
	if(alertMsg == null || alertMsg.trim().length() == 0) {
		alertMsg = "로그인 후 이용 가능합니다.";
	}
	
	if(redirectUrl == null || redirectUrl.trim().length() == 0) {
		redirectUrl = request.getContextPath() + "/main/main.do";
	}
	
	alertMsg = alertMsg.replace("\\", "\\\\").replace("\"", "\\\"");
	redirectUrl = redirectUrl.replace("\\", "\\\\").replace("\"", "\\\"");
%> 
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>KICK-TREFF</title>
</head>
<body>
<script>
	 alert("<%= alertMsg %>");
	 location.replace("<%= redirectUrl %>");
</script>
</body>
</html>