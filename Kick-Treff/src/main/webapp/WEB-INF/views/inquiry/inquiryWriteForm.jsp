<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>문의 작성</title>
<link rel="stylesheet" href="${ctx}/css/style.css" type="text/css">
<script src="${ctx}/js/jquery-3.7.1.min.js"></script>

<script>
$(function(){
    $('#write_form').submit(function(event){
        let isValid = true;

        $('.error-text').text('');

        $('.form-input').each(function(){
            if($(this).val().trim() == ''){
                $(this).val('');
                $(this).next('.error-text')
                       .css('color','red')
                       .text('입력 필수');
                isValid = false;
            }
        });

        if(!isValid){
            event.preventDefault();
        }
    });

    $('.form-input').on('input', function(){
        $(this).next('.error-text').text('');
    });
});
</script>
</head>
<body>

<div class="page-main">
    <jsp:include page="/WEB-INF/views/common/header.jsp"/>

    <div class="content-main">
        <h2>1:1 문의 작성</h2>

        <form id="write_form" action="${ctx}/com/inquiry/inquiryWrite.do" method="post">
            <ul>
                <li>
                    <label for="title">제목</label>
                    <input type="text"
                           name="title"
                           id="title"
                           maxlength="100"
                           class="form-input">
                    <span class="error-text"></span>
                </li>

                <li>
                    <label for="content">문의 내용</label>
                    <textarea name="content"
                              id="content"
                              rows="10"
                              cols="50"
                              class="form-input"></textarea>
                    <span class="error-text"></span>
                </li>
            </ul>

            <div class="align-center">
                <input type="submit" value="등록">
                <input type="button" value="목록"
                       onclick="location.href='${ctx}/cs/myInquiryList.do'">
            </div>
        </form>
    </div>
</div>

</body>
</html>