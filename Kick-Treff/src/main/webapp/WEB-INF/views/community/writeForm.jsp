<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<h2>자유게시판 글쓰기</h2>
  
<form action="${pageContext.request.contextPath}/com/community/write.do" method="post">
    <div>
        <label>카테고리</label>
        <select name="category">
        	<option value="0">자유</option>
            <option value="1">팀원 모집</option>
            <option value="2">정보</option>
            <option value="3">경기 후기</option>
        </select>
    </div>

    <div>
        <label>제목</label>
        <input type="text" name="title" required>
    </div>

    <div>
        <label>내용</label>
        <textarea name="content" rows="10" cols="60" required></textarea>
    </div>

    <input type="submit" value="등록">
</form>