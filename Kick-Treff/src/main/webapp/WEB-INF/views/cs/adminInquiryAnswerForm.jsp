<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>문의 답변 작성</title>
</head>
<body>

<h2>문의 답변 작성</h2>

<c:if test="${empty inquiry}">
    <p>존재하지 않는 문의입니다.</p>
</c:if>

<c:if test="${!empty inquiry}">
    <table border="1">
        <tr>
            <th>제목</th>
            <td>${inquiry.title}</td>
        </tr>
        <tr>
            <th>문의 내용</th>
            <td>${inquiry.content}</td>
        </tr>
        <tr>
            <th>작성일</th>
            <td>${inquiry.created_at}</td>
        </tr>
    </table>

    <br>

    <form action="${pageContext.request.contextPath}/admin/inquiryAnswer.do" method="post">
        <input type="hidden" name="inquiry_num" value="${inquiry.inquiry_num}">

        <textarea name="answer" rows="10" cols="70" required>${inquiry.answer}</textarea>
        <br>

        <input type="submit" value="답변 등록">
        <input type="button" value="취소"
               onclick="location.href='${pageContext.request.contextPath}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}'">
    </form>
</c:if>

</body>
</html>