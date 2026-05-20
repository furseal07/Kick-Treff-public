<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%-- errorMsg가 있으면 alert 후 뒤로가기, 폼은 렌더링하지 않음 --%>
<c:if test="${not empty errorMsg}">
<script>
    alert('<c:out value="${errorMsg}"/>');
    history.go(-1);
</script>
</c:if>

<%-- errorMsg가 없을 때만 폼 렌더링 --%>
<c:if test="${empty errorMsg}">
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>로그인</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css" type="text/css">
</head>
<body>
<div class="page-main">
    <jsp:include page="/WEB-INF/views/common/header.jsp"/>
    <div class="content-main">
        <h4>로그인</h4>
        <form action="${pageContext.request.contextPath}/users/loginUser.do" method="post">
            <table>
                <tr>
                    <td>아이디</td>
                    <td>
                        <input type="text" name="login_id"
                               value="<c:out value='${param.login_id}'/>"
                               placeholder="아이디 입력" required>
                    </td>
                </tr>
                <tr>
                    <td>비밀번호</td>
                    <td>
                        <input type="password" name="passwd" placeholder="비밀번호 입력" required>
                    </td>
                </tr>
                <tr>
                    <td colspan="2" style="text-align:center;">
                        <input type="submit" value="로그인">
                        <input type="button" value="회원가입"
                               onclick="location.href='${pageContext.request.contextPath}/users/joinUser.do'">
                    </td>
                </tr>
            </table>
        </form>
    </div>
</div>
</body>
</html>
</c:if>