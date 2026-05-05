<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>공지사항 작성</title>
</head>
<body>

<div class="container">
	<h2>공지사항 작성</h2>
	<form action="${pageContext.request.contextPath}/admin/noticeWrite.do" method="post">
		<label>제목</label>
		<input type="text" name="title" required>
		
		<label>내용</label>
		<textarea name ="content" required></textarea>
		
		<div class="btn">
			<input type="submit" value="등록">
			<input type="button" value="목록"
			onclick="loction.href='${pageContext.request.contextPath}/cs/noticeList.do'">
		</div>
	
	</form>
</div>
</body>
</html>