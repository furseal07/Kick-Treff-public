<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>공지사항 수정</title>
</head>
<body>
	<div class="container">
		<h2>공지사항 수정</h2>
		
		<form action="${pageContext.request.contextPath}/admin/noticeUpdate.do" method="post">
			 <!-- 숨겨진 PK -->
    	    <input type="hidden" name="notice_num" value="${notice.notice_num}">
		
			<label>제목</label>
			<input type="text" name="title" value="${notice.title}" required>
			
			<label>내용</label>
			<textarea name="content" required>${notice.content}</textarea>
			
			
			<div class="btn">
				<input type="submit" value="수정">
				<input type="button" value="취소" onclick="location.href='${pageContext.request.contextPath}/cs/noticeDetail.do?notice_num=${notice.notice_num }'">
			</div>
			
		</form>
		
	</div>
</body>
</html>