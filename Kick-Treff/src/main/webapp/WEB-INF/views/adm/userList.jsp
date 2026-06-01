<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="관리자 회원 관리" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-users" />
<c:set var="pageCss"    value="admin-user.css" />
<c:set var="pagingCss"  value="paging-util.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="au-user-list-page">

<section class="au-hero">
  <div>
    <div class="au-eyebrow">ADM · USER MANAGEMENT</div>
    <h1 class="au-title">USER CONTROL</h1>
    <p class="au-desc">
      전체 회원을 조회하고 상태, Role, 검색어 기준으로 필터링합니다.
      신고 처리 후 정지된 회원도 이 화면에서 바로 확인할 수 있습니다.
    </p>
  </div>

  <div class="au-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/dashboard.do">대시보드</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/user/list.do?status=2">정지 회원 보기</a>
  </div>
</section>

<section class="au-stat-grid">
  <a class="au-stat-card" href="${ctx}/adm/user/list.do">
    <span class="au-stat-label">현재 검색 결과</span>
    <strong class="au-stat-value"><fmt:formatNumber value="${count}" /></strong>
    <span class="au-stat-sub">filtered rows</span>
  </a>

  <a class="au-stat-card success" href="${ctx}/adm/user/list.do?status=1">
    <span class="au-stat-label">ACTIVE</span>
    <strong class="au-stat-value"><fmt:formatNumber value="${activeCount}" /></strong>
    <span class="au-stat-sub">정상 회원</span>
  </a>

  <a class="au-stat-card warning" href="${ctx}/adm/user/list.do?status=2">
    <span class="au-stat-label">SUSPENDED</span>
    <strong class="au-stat-value"><fmt:formatNumber value="${suspendedCount}" /></strong>
    <span class="au-stat-sub">정지 회원</span>
  </a>

  <a class="au-stat-card danger" href="${ctx}/adm/user/list.do?status=3">
    <span class="au-stat-label">DELETED</span>
    <strong class="au-stat-value"><fmt:formatNumber value="${deletedCount}" /></strong>
    <span class="au-stat-sub">탈퇴 처리</span>
  </a>
</section>

<section class="au-role-grid">
  <a class="au-role-chip ${roleFilter eq 'USR' ? 'on' : ''}" href="${ctx}/adm/user/list.do?roleFilter=USR">
    <span>USR</span><strong><fmt:formatNumber value="${usrCount}" /></strong>
  </a>
  <a class="au-role-chip ${roleFilter eq 'LDR' ? 'on' : ''}" href="${ctx}/adm/user/list.do?roleFilter=LDR">
    <span>LDR</span><strong><fmt:formatNumber value="${ldrCount}" /></strong>
  </a>
  <a class="au-role-chip ${roleFilter eq 'REF' ? 'on' : ''}" href="${ctx}/adm/user/list.do?roleFilter=REF">
    <span>REF</span><strong><fmt:formatNumber value="${refCount}" /></strong>
  </a>
  <a class="au-role-chip ${roleFilter eq 'ADM' ? 'on' : ''}" href="${ctx}/adm/user/list.do?roleFilter=ADM">
    <span>ADM</span><strong><fmt:formatNumber value="${admCount}" /></strong>
  </a>
</section>

<section class="au-filter-panel">
  <form class="au-filter-form" action="${ctx}/adm/user/list.do" method="get">
    <div class="au-filter-row">
      <div class="form-group">
        <label class="bs-label" for="status">회원 상태</label>
        <select class="bs-select" id="status" name="status">
          <option value="">전체</option>
          <option value="1" <c:if test="${status eq '1'}">selected</c:if>>ACTIVE</option>
          <option value="2" <c:if test="${status eq '2'}">selected</c:if>>SUSPENDED</option>
          <option value="3" <c:if test="${status eq '3'}">selected</c:if>>DELETED</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="roleFilter">Role</label>
        <select class="bs-select" id="roleFilter" name="roleFilter">
          <option value="">전체</option>
          <option value="USR" <c:if test="${roleFilter eq 'USR'}">selected</c:if>>USR</option>
          <option value="LDR" <c:if test="${roleFilter eq 'LDR'}">selected</c:if>>LDR</option>
          <option value="REF" <c:if test="${roleFilter eq 'REF'}">selected</c:if>>REF</option>
          <option value="ADM" <c:if test="${roleFilter eq 'ADM'}">selected</c:if>>ADM</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="sort">정렬</label>
        <select class="bs-select" id="sort" name="sort">
          <option value="latest" <c:if test="${sort eq 'latest'}">selected</c:if>>가입일 최신순</option>
          <option value="login" <c:if test="${sort eq 'login'}">selected</c:if>>최근 로그인순</option>
          <option value="nickname" <c:if test="${sort eq 'nickname'}">selected</c:if>>닉네임순</option>
          <option value="suspended" <c:if test="${sort eq 'suspended'}">selected</c:if>>정지 만료일순</option>
        </select>
      </div>
    </div>

    <div class="au-filter-row au-filter-row--search">
      <div class="form-group">
        <label class="bs-label" for="searchType">검색 기준</label>
        <select class="bs-select" id="searchType" name="searchType">
          <option value="all" <c:if test="${searchType eq 'all'}">selected</c:if>>전체</option>
          <option value="loginId" <c:if test="${searchType eq 'loginId'}">selected</c:if>>아이디</option>
          <option value="nickname" <c:if test="${searchType eq 'nickname'}">selected</c:if>>닉네임</option>
          <option value="name" <c:if test="${searchType eq 'name'}">selected</c:if>>이름</option>
          <option value="email" <c:if test="${searchType eq 'email'}">selected</c:if>>이메일</option>
        </select>
      </div>

      <div class="form-group au-filter-keyword">
        <label class="bs-label" for="keyword">검색어</label>
        <input class="bs-input" type="text" id="keyword" name="keyword"
               value="${fn:escapeXml(keyword)}"
               placeholder="아이디, 닉네임, 이름, 이메일로 검색">
      </div>

      <div class="au-filter-actions">
        <button class="bs-btn bs-btn-primary bs-btn-md" type="submit">검색</button>
        <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/user/list.do">초기화</a>
      </div>
    </div>
  </form>
</section>

<section class="au-table-panel">
  <div class="au-panel-head">
    <div>
      <div class="au-panel-kicker">USER LIST</div>
      <h2 class="au-panel-title">회원 목록</h2>
    </div>
    <span class="au-panel-count">총 <fmt:formatNumber value="${count}" />명</span>
  </div>

  <c:choose>
    <c:when test="${empty userList}">
      <div class="au-empty">
        <div class="au-empty-icon">👥</div>
        <div class="au-empty-title">회원 데이터가 없습니다.</div>
        <p class="au-empty-desc">검색 조건을 변경하거나 USERS 더미 데이터를 확인하세요.</p>
      </div>
    </c:when>

    <c:otherwise>
      <div class="au-table">
        <div class="au-thead">
          <div>No.</div>
          <div>회원</div>
          <div>Role</div>
          <div>상태</div>
          <div>소속팀</div>
          <div>티어</div>
          <div>가입일</div>
          <div>최근 로그인</div>
          <div>관리</div>
        </div>

        <c:forEach var="u" items="${userList}">
          <div class="au-row">
            <div class="au-cell au-num">#<c:out value="${u.userNum}" /></div>

            <div class="au-cell">
              <div class="au-user">
                <div class="au-avatar">
                  <c:out value="${fn:substring(u.displayNickname, 0, 1)}" />
                </div>
                <div class="au-user-body">
                  <div class="au-user-name"><c:out value="${u.displayNickname}" /></div>
                  <div class="au-user-id">@<c:out value="${u.loginId}" /></div>
                  <div class="au-user-email"><c:out value="${u.displayEmail}" /></div>
                </div>
              </div>
            </div>

            <div class="au-cell">
              <span class="au-role ${u.roleBadgeClass}">
                <c:out value="${u.roleLabel}" />
              </span>
            </div>

            <div class="au-cell">
              <span class="au-status ${u.statusBadgeClass}">
                <span class="au-dot"></span>
                <c:out value="${u.statusLabel}" />
              </span>
            </div>

            <div class="au-cell">
              <div class="au-club-name"><c:out value="${u.displayClubName}" /></div>
              <div class="au-club-meta"><c:out value="${u.clubRoleLabel}" /></div>
            </div>

            <div class="au-cell">
              <span class="au-tier ${u.tierBadgeClass}">
                <c:out value="${u.tierLabel}" />
              </span>
              <div class="au-tier-score"><fmt:formatNumber value="${u.tierScore}" /> pts</div>
            </div>

            <div class="au-cell au-date">
              <fmt:formatDate value="${u.createdAt}" pattern="yyyy.MM.dd" />
            </div>

            <div class="au-cell au-date">
              <c:choose>
                <c:when test="${not empty u.lastLoginAt}">
                  <fmt:formatDate value="${u.lastLoginAt}" pattern="yyyy.MM.dd" />
                </c:when>
                <c:otherwise>-</c:otherwise>
              </c:choose>
            </div>

            <div class="au-cell">
              <a class="au-action" href="${ctx}/adm/user/detail.do?user_num=${u.userNum}">
                상세
              </a>
            </div>
          </div>
        </c:forEach>
      </div>

      <div class="au-paging">
        ${pagingHtml}
      </div>
    </c:otherwise>
  </c:choose>
</section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>