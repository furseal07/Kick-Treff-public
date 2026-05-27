<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%--
  커뮤니티 공통 사이드바
  사용자 대시보드 사이드바(_sidebar-user.jsp)와 동일한 kt-sidebar / sb-* 구조 사용

  사용 전 설정 가능한 변수:
  - commActive : notice / free / recruit / info / review / myPosts

  선택적으로 넘길 수 있는 카운트:
  - noticeMenuCount
  - freeMenuCount
  - recruitMenuCount
  - infoMenuCount
  - reviewMenuCount

  ※ 기존 하드코딩 카운트 제거
--%>

<c:if test="${empty ctx}">
  <c:set var="ctx" value="${pageContext.request.contextPath}" />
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

<aside class="kt-sidebar comm-sidebar" aria-label="커뮤니티 사이드바">

  <%-- 게시판 --%>
  <div class="sb-section">
    <div class="sb-group-title">게시판</div>

    <a class="sb-item ${commActive eq 'notice' ? 'on' : ''}"
       href="${ctx}/com/notice/list.do">
      <span class="sb-dot"></span>
      공지사항

      <c:if test="${not empty noticeMenuCount and noticeMenuCount > 0}">
        <span class="sb-badge">
          <c:out value="${noticeMenuCount}" />
        </span>
      </c:if>
    </a>

    <a class="sb-item ${commActive eq 'free' ? 'on' : ''}"
       href="${ctx}/com/community/list.do?category=all">
      <span class="sb-dot"></span>
      자유게시판

      <c:if test="${not empty freeMenuCount and freeMenuCount > 0}">
        <span class="sb-badge">
          <c:out value="${freeMenuCount}" />
        </span>
      </c:if>
    </a>

    <a class="sb-item ${commActive eq 'recruit' ? 'on' : ''}"
       href="${ctx}/com/community/list.do?category=1">
      <span class="sb-dot"></span>
      팀원 모집

      <c:if test="${not empty recruitMenuCount and recruitMenuCount > 0}">
        <span class="sb-badge">
          <c:out value="${recruitMenuCount}" />
        </span>
      </c:if>
    </a>

    <a class="sb-item ${commActive eq 'info' ? 'on' : ''}"
       href="${ctx}/com/community/list.do?category=2">
      <span class="sb-dot"></span>
      정보

      <c:if test="${not empty infoMenuCount and infoMenuCount > 0}">
        <span class="sb-badge">
          <c:out value="${infoMenuCount}" />
        </span>
      </c:if>
    </a>

    <a class="sb-item ${commActive eq 'review' ? 'on' : ''}"
       href="${ctx}/com/community/list.do?category=3">
      <span class="sb-dot"></span>
      경기 후기

      <c:if test="${not empty reviewMenuCount and reviewMenuCount > 0}">
        <span class="sb-badge">
          <c:out value="${reviewMenuCount}" />
        </span>
      </c:if>
    </a>
  </div>

  <div class="sb-divider"></div>

  <%-- 내 활동 --%>
  <c:if test="${not empty sessionScope.user_num or not empty sessionScope.loginUser}">
    <div class="sb-section">
      <div class="sb-group-title">내 활동</div>

      <a class="sb-item ${commActive eq 'myPosts' ? 'on' : ''}"
         href="${ctx}/com/community/myPosts.do">
        <span class="sb-dot"></span>
        내가 쓴 게시글
        <span class="sb-badge">ME</span>
      </a>
    </div>
  </c:if>

</aside>