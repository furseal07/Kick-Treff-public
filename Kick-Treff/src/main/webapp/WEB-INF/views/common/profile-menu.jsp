<%-- WEB-INF/views/common/profile-menu.jsp --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="loginUser" value="${sessionScope.loginUser}" />

<%-- 기본 대시보드 주소 --%>
<c:set var="profileDashboardUrl" value="${ctx}/user/dashboard.do" />

<%-- 권한별 대시보드 주소 --%>
<c:choose>
  <c:when test="${loginUser.role == 9}">
    <c:set var="profileDashboardUrl" value="${ctx}/adm/dashboard.do" />
  </c:when>
  <c:when test="${loginUser.role == 3}">
    <c:set var="profileDashboardUrl" value="${ctx}/ref/dashboard.do" />
  </c:when>
  <c:otherwise>
    <c:set var="profileDashboardUrl" value="${ctx}/user/dashboard.do" />
  </c:otherwise>
</c:choose>

<%-- 기본 프로필 이미지 --%>
<c:set var="profileImgSrc" value="${ctx}/images/default-profile.svg" />

<%-- DB에 프로필 이미지가 있으면 사용
     현재 더미 데이터 기준: /uploads/profile/user05.png 형태라서 ctx를 앞에 붙임 --%>
<c:if test="${not empty loginUser.profile_image}">
  <c:set var="profileImgSrc" value="${ctx}${loginUser.profile_image}" />
</c:if>

<div class="bs-profile-wrap" id="profileWrap">

  <button type="button"
          class="bs-nav-profile"
          id="profileBtn"
          aria-label="프로필 메뉴"
          aria-haspopup="true"
          aria-expanded="false"
          aria-controls="profileDropdown">

    <img src="${profileImgSrc}"
         alt="프로필"
         class="bs-nav-profile-img"
         onerror="this.onerror=null; this.src='${ctx}/images/default-profile.svg';">
  </button>

  <div class="bs-profile-dropdown"
       id="profileDropdown"
       role="dialog"
       aria-label="프로필 메뉴">

    <div class="bs-profile-header">
      <span class="bs-profile-title">내 메뉴</span>
    </div>

    <div class="bs-profile-user">
      <img src="${profileImgSrc}"
           alt="프로필"
           class="bs-profile-user-img"
           onerror="this.onerror=null; this.src='${ctx}/images/default-profile.svg';">

      <div class="bs-profile-user-info">
        <strong class="bs-profile-user-name">
          <c:choose>
            <c:when test="${not empty loginUser.nickname}">
              <c:out value="${loginUser.nickname}" />
            </c:when>
            <c:when test="${not empty sessionScope.user_id}">
              <c:out value="${sessionScope.user_id}" />
            </c:when>
            <c:otherwise>
              내 프로필
            </c:otherwise>
          </c:choose>
        </strong>

        <span class="bs-profile-user-id">
          @<c:out value="${sessionScope.user_id}" />
        </span>
      </div>
    </div>

    <div class="bs-profile-menu">
      <a class="bs-profile-menu-item" href="${profileDashboardUrl}">
        <span class="bs-profile-menu-icon">▦</span>
        <span>내 대시보드</span>
      </a>

      <a class="bs-profile-menu-item bs-profile-menu-logout"
         href="${ctx}/users/logoutUser.do"
         onclick="alert('정상적으로 로그아웃 되었습니다.');">
        <span class="bs-profile-menu-icon">⏻</span>
        <span>로그아웃</span>
      </a>
    </div>

  </div>
</div>