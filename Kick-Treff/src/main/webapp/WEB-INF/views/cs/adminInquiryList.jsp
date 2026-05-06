<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>관리자 문의 목록</title>
</head>
<body>

<h2>관리자 문의 목록</h2>

<c:if test="${empty list}">
    <p>등록된 문의가 없습니다.</p>
</c:if>

<c:if test="${!empty list}">
    <table border="1">
        <tr>
            <th>문의번호</th>
            <th>회원번호</th>
            <th>제목</th>
            <th>상태</th>
            <th>작성일</th>
            <th>답변일</th>
        </tr>

        <c:forEach var="inquiry" items="${list}">
            <tr>
                <td>${inquiry.inquiry_num}</td>
                <td>${inquiry.user_num}</td>
                <td>
                    <a href="${pageContext.request.contextPath}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">
                        ${inquiry.title}
                    </a>
                </td>
                <td>
                    <c:choose>
                        <c:when test="${inquiry.status == '2'}">답변완료</c:when>
                        <c:otherwise>답변대기</c:otherwise>
                    </c:choose>
                </td>
                <td>${inquiry.created_at}</td>
                <td>${inquiry.answered_at}</td>
            </tr>
        </c:forEach>
    </table>
</c:if>

</body>
</html>