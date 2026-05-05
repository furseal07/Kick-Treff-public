<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>관리자 문의 상세</title>
</head>
<body>

<h2>관리자 문의 상세</h2>

<c:if test="${empty inquiry}">
    <p>존재하지 않는 문의입니다.</p>
</c:if>

<c:if test="${!empty inquiry}">
    <table border="1">
        <tr>
            <th>문의번호</th>
            <td>${inquiry.inquiry_num}</td>
        </tr>
        <tr>
            <th>회원번호</th>
            <td>${inquiry.user_num}</td>
        </tr>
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
        <tr>
            <th>상태</th>
            <td>
                <c:choose>
                    <c:when test="${inquiry.status == '2'}">답변완료</c:when>
                    <c:otherwise>답변대기</c:otherwise>
                </c:choose>
            </td>
        </tr>
        <tr>
            <th>기존 답변</th>
            <td>
                <c:choose>
                    <c:when test="${!empty inquiry.answer}">
                        ${inquiry.answer}<br>
                        답변일 : ${inquiry.answered_at}
                    </c:when>
                    <c:otherwise>
                        아직 답변이 없습니다.
                    </c:otherwise>
                </c:choose>
            </td>
        </tr>
    </table>

    <br>

    <input type="button" value="목록"
           onclick="location.href='${pageContext.request.contextPath}/admin/inquiryList.do'">

    <input type="button" value="답변 작성"
           onclick="location.href='${pageContext.request.contextPath}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}'">
</c:if>

</body>
</html>