<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>공지사항</title>
<!-- link 필요 -->
</head>
<body>
	<div class="page-main"></div>
		<h2>공지사항</h2>
		
		<c:if test="${empty list}">
			<div class="result-display">
				등록된 공지사항이 없습니다.
			</div>
		</c:if>
		
		<c:if test="${!empty list }">
			<table border="1">
				<tr>
					<th>번호</th>
					<th>제목</th>
					<th>작성일</th>
				</tr>
				
				<c:forEach var="notice" items="${list}">
					<tr>
						<td>${notice.notice_num}</td>
						<td>
							<a href="${pageContext.request.contextPath}/cs/noticeDetail.do?notice_num=${notice.notice_num}">
								${notice.title}
							</a>
						</td>
						<td>${notice.created_at}</td>
					</tr>
				</c:forEach>
				
				
				
			</table>
		</c:if>
		
		
</body>
</html>