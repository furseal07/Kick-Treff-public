<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
 <%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>공지사항 상세</title>
</head>
<body>

<h2>공지사항 상세</h2>

<c:if test="${empty notice}">
	<p>존재하지 않는 공지입니다.
</c:if>

<c:if test="${!empty notice}">
	<table border="1">
		<tr>
			<th>번호</th>
			<td>${notice.notice_num}</td>
		</tr>
		<tr>
			<th>제목</th>
			<td>${notice.title }</td>
		</tr>
		<tr>
			<th>내용</th>
			<td>${notice.content}</td>
		</tr>
		<tr>
			<th>작성일</th>
			<td>${notice.create_at}</td>
		</tr>
	</table>
</c:if>

<br>

<a href="${pageContext.request.contextPath}/adm/notice/list.do">목록으로</a>

</body>
</html>