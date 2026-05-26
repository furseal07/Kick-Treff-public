<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%--
  커뮤니티 공통 사이드바

  사용 전 설정 가능한 변수:
  - commSideClass  : aside class명
  - commSidePrefix : 내부 item class prefix
  - commActive     : notice / free / recruit / info / review / myPosts
  - noticeMenuCount, freeMenuCount, recruitMenuCount, infoMenuCount, reviewMenuCount
--%>

<c:if test="${empty ctx}">
  <c:set var="ctx" value="${pageContext.request.contextPath}" />
</c:if>

<c:if test="${empty commSideClass}">
  <c:set var="commSideClass" value="cm-left" />
</c:if>

<c:if test="${empty commSidePrefix}">
  <c:set var="commSidePrefix" value="cm-left" />
</c:if>

<c:if test="${empty noticeMenuCount}">
  <c:set var="noticeMenuCount" value="8" />
</c:if>

<c:if test="${empty freeMenuCount}">
  <c:set var="freeMenuCount" value="247" />
</c:if>

<c:if test="${empty recruitMenuCount}">
  <c:set var="recruitMenuCount" value="38" />
</c:if>

<c:if test="${empty infoMenuCount}">
  <c:set var="infoMenuCount" value="84" />
</c:if>

<c:if test="${empty reviewMenuCount}">
  <c:set var="reviewMenuCount" value="125" />
</c:if>

<%-- commActive를 따로 안 넘기면 category 파라미터 기준으로 자동 판단 --%>
<c:if test="${empty commActive}">
  <c:choose>
    <c:when test="${param.category eq '1' or param.category eq 'recruit'}">
      <c:set var="commActive" value="recruit" />
    </c:when>
    <c:when test="${param.category eq '2' or param.category eq 'info'}">
      <c:set var="commActive" value="info" />
    </c:when>
    <c:when test="${param.category eq '3' or param.category eq 'review'}">
      <c:set var="commActive" value="review" />
    </c:when>
    <c:otherwise>
      <c:set var="commActive" value="free" />
    </c:otherwise>
  </c:choose>
</c:if>

<aside class="${commSideClass}" aria-label="커뮤니티 사이드바">
  <div class="${commSidePrefix}-section">
    <div class="${commSidePrefix}-label comm-side-label">게시판</div>

	<a class="${commSidePrefix}-item comm-side-item ${commActive eq 'notice' ? 'on' : ''}"
	   href="${ctx}/com/notice/list.do">
	  <span class="${commSidePrefix}-icon comm-side-icon">📢</span>
	  <span class="${commSidePrefix}-text comm-side-text">공지사항</span>
	  <span class="${commSidePrefix}-count comm-side-count lime">
	    <c:out value="${noticeMenuCount}" />
	  </span>
	</a>

	<a class="${commSidePrefix}-item comm-side-item ${commActive eq 'free' ? 'on' : ''}"
	   href="${ctx}/com/community/list.do?category=all">
	  <span class="${commSidePrefix}-icon comm-side-icon">📋</span>
	  <span class="${commSidePrefix}-text comm-side-text">자유게시판</span>
	  <span class="${commSidePrefix}-count comm-side-count">
	    <c:out value="${freeMenuCount}" />
	  </span>
	</a>
	
	<a class="${commSidePrefix}-item comm-side-item ${commActive eq 'recruit' ? 'on' : ''}"
	   href="${ctx}/com/community/list.do?category=1">
	  <span class="${commSidePrefix}-icon comm-side-icon">🙋</span>
	  <span class="${commSidePrefix}-text comm-side-text">팀원 모집</span>
	  <span class="${commSidePrefix}-count comm-side-count">
	    <c:out value="${recruitMenuCount}" />
	  </span>
	</a>
	
	<a class="${commSidePrefix}-item comm-side-item ${commActive eq 'info' ? 'on' : ''}"
	   href="${ctx}/com/community/list.do?category=2">
	  <span class="${commSidePrefix}-icon comm-side-icon">💡</span>
	  <span class="${commSidePrefix}-text comm-side-text">정보</span>
	  <span class="${commSidePrefix}-count comm-side-count">
	    <c:out value="${infoMenuCount}" />
	  </span>
	</a>
	
	<a class="${commSidePrefix}-item comm-side-item ${commActive eq 'review' ? 'on' : ''}"
	   href="${ctx}/com/community/list.do?category=3">
	  <span class="${commSidePrefix}-icon comm-side-icon">🏆</span>
	  <span class="${commSidePrefix}-text comm-side-text">경기 후기</span>
	  <span class="${commSidePrefix}-count comm-side-count">
	    <c:out value="${reviewMenuCount}" />
	  </span>
	</a>
  </div>
  <br>
  <c:if test="${not empty sessionScope.user_num or not empty sessionScope.loginUser}">
    <div class="${commSidePrefix}-section comm-personal-section">
      <div class="${commSidePrefix}-label comm-side-label">내 활동</div>

      <a class="${commSidePrefix}-item comm-side-item comm-personal-item ${commActive eq 'myPosts' ? 'on' : ''}"
         href="${ctx}/com/community/myPosts.do">
        <span class="${commSidePrefix}-icon comm-side-icon">✍</span>
        <span class="${commSidePrefix}-text comm-side-text">내가 쓴 게시글</span>
        <span class="${commSidePrefix}-count comm-side-count lime">ME</span>
      </a>
    </div>
  </c:if>  
  
</aside>