<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="관리자 회원 상세" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-users" />
<c:set var="pageCss"    value="admin-user.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="au-user-detail-page">

<section class="au-hero au-hero--detail">
  <div>
    <div class="au-eyebrow">ADM · USER DETAIL</div>
    <h1 class="au-title">USER #<c:out value="${member.userNum}" /></h1>
    <p class="au-desc">
      회원 기본 정보, 소속 클럽, 활동 지표, 신고/문의 이력을 확인하고 계정 상태를 변경합니다.
    </p>
  </div>

  <div class="au-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/user/list.do">회원 목록</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/report/list.do?searchType=target&keyword=${member.displayNickname}">
      관련 신고
    </a>
  </div>
</section>

<section class="au-profile-head">
  <div class="au-profile-main">
    <div class="au-profile-avatar">
      <c:out value="${fn:substring(member.displayNickname, 0, 1)}" />
    </div>

    <div class="au-profile-text">
      <div class="au-profile-name">
        <c:out value="${member.displayNickname}" />
      </div>
      <div class="au-profile-id">
        @<c:out value="${member.loginId}" /> · #<c:out value="${member.userNum}" />
      </div>
      <div class="au-profile-badges">
        <span class="au-role ${member.roleBadgeClass}">
          <c:out value="${member.roleLabel}" />
        </span>
        <span class="au-status ${member.statusBadgeClass}">
          <span class="au-dot"></span>
          <c:out value="${member.statusLabel}" />
        </span>
        <span class="au-tier ${member.tierBadgeClass}">
          <c:out value="${member.tierLabel}" />
        </span>
      </div>
    </div>
  </div>

  <div class="au-profile-side">
    <div class="au-profile-side-item">
      <span>가입일</span>
      <strong><fmt:formatDate value="${member.createdAt}" pattern="yyyy.MM.dd" /></strong>
    </div>
    <div class="au-profile-side-item">
      <span>최근 로그인</span>
      <strong>
        <c:choose>
          <c:when test="${not empty member.lastLoginAt}">
            <fmt:formatDate value="${member.lastLoginAt}" pattern="yyyy.MM.dd" />
          </c:when>
          <c:otherwise>-</c:otherwise>
        </c:choose>
      </strong>
    </div>
  </div>
</section>

<section class="au-detail-grid">
  <article class="au-detail-card">
    <span class="au-detail-label">경기 수</span>
    <strong class="au-detail-value"><fmt:formatNumber value="${member.matchCount}" /></strong>
    <span class="au-detail-sub">참석 체크 기준</span>
  </article>

  <article class="au-detail-card success">
    <span class="au-detail-label">골 / 어시</span>
    <strong class="au-detail-value">
      <fmt:formatNumber value="${member.goalTotal}" /> / <fmt:formatNumber value="${member.assistTotal}" />
    </strong>
    <span class="au-detail-sub">match_player_records</span>
  </article>

  <article class="au-detail-card warning">
    <span class="au-detail-label">MOM / 매너</span>
    <strong class="au-detail-value">
      <fmt:formatNumber value="${member.momCount}" /> / <fmt:formatNumber value="${member.mannerCount}" />
    </strong>
    <span class="au-detail-sub">votes</span>
  </article>

  <article class="au-detail-card danger">
    <span class="au-detail-label">미처리 신고</span>
    <strong class="au-detail-value"><fmt:formatNumber value="${member.reportPendingCount}" /></strong>
    <span class="au-detail-sub">target_id 기준</span>
  </article>
</section>

<section class="au-detail-layout">
  <div class="au-detail-main">

    <article class="au-panel">
      <div class="au-panel-head">
        <div>
          <div class="au-panel-kicker">PROFILE</div>
          <h2 class="au-panel-title">기본 정보</h2>
        </div>
      </div>

      <div class="au-info-grid">
        <div class="au-info-row">
          <span>회원 번호</span>
          <strong>#<c:out value="${member.userNum}" /></strong>
        </div>
        <div class="au-info-row">
          <span>아이디</span>
          <strong><c:out value="${member.loginId}" /></strong>
        </div>
        <div class="au-info-row">
          <span>이름</span>
          <strong><c:out value="${member.maskedName}" /></strong>
        </div>
        <div class="au-info-row">
          <span>닉네임</span>
          <strong><c:out value="${member.displayNickname}" /></strong>
        </div>
        <div class="au-info-row">
          <span>이메일</span>
          <strong><c:out value="${member.displayEmail}" /></strong>
        </div>
        <div class="au-info-row">
          <span>전화번호</span>
          <strong><c:out value="${member.displayPhone}" /></strong>
        </div>
        <div class="au-info-row">
          <span>성별</span>
          <strong><c:out value="${member.genderLabel}" /></strong>
        </div>
        <div class="au-info-row">
          <span>생년월일</span>
          <strong>
            <c:choose>
              <c:when test="${not empty member.birthDate}">
                <fmt:formatDate value="${member.birthDate}" pattern="yyyy.MM.dd" />
              </c:when>
              <c:otherwise>-</c:otherwise>
            </c:choose>
          </strong>
        </div>
        <div class="au-info-row au-info-row--wide">
          <span>주소</span>
          <strong><c:out value="${member.fullAddress}" /></strong>
        </div>
      </div>
    </article>

    <article class="au-panel">
      <div class="au-panel-head">
        <div>
          <div class="au-panel-kicker">CLUB / POINT</div>
          <h2 class="au-panel-title">소속 및 포인트</h2>
        </div>
      </div>

      <div class="au-info-grid">
        <div class="au-info-row">
          <span>소속팀</span>
          <strong><c:out value="${member.displayClubName}" /></strong>
        </div>
        <div class="au-info-row">
          <span>팀 내 역할</span>
          <strong><c:out value="${member.clubRoleLabel}" /></strong>
        </div>
        <div class="au-info-row">
          <span>활동 지역</span>
          <strong><c:out value="${member.displayClubRegion}" /></strong>
        </div>
        <div class="au-info-row">
          <span>티어 점수</span>
          <strong><fmt:formatNumber value="${member.tierScore}" /> pts</strong>
        </div>
        <div class="au-info-row au-info-row--wide">
          <span>포인트 잔액</span>
          <strong><fmt:formatNumber value="${member.pointBalance}" /> P</strong>
        </div>
      </div>
    </article>

    <article class="au-panel">
      <div class="au-panel-head">
        <div>
          <div class="au-panel-kicker">ACTIVITY LOG</div>
          <h2 class="au-panel-title">활동 요약</h2>
        </div>
      </div>

      <div class="au-activity-grid">
        <div class="au-activity-item">
          <span>받은 신고</span>
          <strong><fmt:formatNumber value="${member.reportReceivedCount}" /></strong>
        </div>
        <div class="au-activity-item">
          <span>미처리 신고</span>
          <strong><fmt:formatNumber value="${member.reportPendingCount}" /></strong>
        </div>
        <div class="au-activity-item">
          <span>문의 작성</span>
          <strong><fmt:formatNumber value="${member.inquiryCount}" /></strong>
        </div>
        <div class="au-activity-item">
          <span>게시글</span>
          <strong><fmt:formatNumber value="${member.postCount}" /></strong>
        </div>
        <div class="au-activity-item">
          <span>댓글</span>
          <strong><fmt:formatNumber value="${member.commentCount}" /></strong>
        </div>
        <div class="au-activity-item">
          <span>심판 기록 경기</span>
          <strong><fmt:formatNumber value="${member.recordedMatchCount}" /></strong>
        </div>
      </div>
    </article>

  </div>

  <aside class="au-detail-side">

    <article class="au-panel">
      <div class="au-panel-head">
        <div>
          <div class="au-panel-kicker">STATUS CONTROL</div>
          <h2 class="au-panel-title">계정 상태 변경</h2>
        </div>
      </div>

      <div class="au-status-current">
        <span>현재 상태</span>
        <strong class="${member.statusBadgeClass}">
          <c:out value="${member.statusLabel}" />
        </strong>
        <em>정지 만료: <c:out value="${member.suspensionLabel}" /></em>
      </div>

      <c:choose>
        <c:when test="${member.role == 9}">
          <div class="au-protected-box">
            관리자 계정은 화면에서 상태 변경할 수 없습니다.
            ADM 권한은 DB 직접 관리 정책으로 유지합니다.
          </div>
        </c:when>

        <c:otherwise>
          <form class="au-status-form" method="post" action="${ctx}/adm/user/status.do">
            <input type="hidden" name="user_num" value="${member.userNum}">

            <div class="form-group">
              <label class="bs-label" for="status">변경 상태 <span class="req">*</span></label>
              <select class="bs-select" id="status" name="status">
                <option value="1" <c:if test="${member.status == 1}">selected</c:if>>ACTIVE</option>
                <option value="2" <c:if test="${member.status == 2}">selected</c:if>>SUSPENDED</option>
                <option value="3" <c:if test="${member.status == 3}">selected</c:if>>DELETED</option>
              </select>
            </div>

            <div class="form-group">
              <label class="bs-label" for="suspensionDays">정지 기간</label>
              <select class="bs-select" id="suspensionDays" name="suspensionDays">
                <option value="7">7일 정지</option>
                <option value="30">30일 정지</option>
                <option value="9999">영구 정지</option>
              </select>
              <div class="form-hint">SUSPENDED 선택 시에만 적용됩니다.</div>
            </div>

            <div class="form-group">
              <label class="bs-label" for="reason">변경 사유 <span class="req">*</span></label>
              <textarea class="bs-textarea au-reason" id="reason" name="reason"
                        placeholder="상태 변경 사유를 200자 이내로 입력하세요."></textarea>
            </div>

            <button class="bs-btn bs-btn-primary bs-btn-md" type="submit"
                    onclick="return confirm('회원 상태를 변경하시겠습니까?');">
              상태 변경 저장
            </button>
          </form>
        </c:otherwise>
      </c:choose>
    </article>

    <article class="au-panel">
      <div class="au-panel-head">
        <div>
          <div class="au-panel-kicker">SHORTCUTS</div>
          <h2 class="au-panel-title">연결 기능</h2>
        </div>
      </div>

      <div class="au-shortcut-list">
        <a href="${ctx}/adm/report/list.do?searchType=target&keyword=${member.displayNickname}">
          신고 목록에서 조회 →
        </a>
        <a href="${ctx}/adm/inquiryList.do?searchType=writer&keyword=${member.displayNickname}">
          문의 목록에서 조회 →
        </a>
        <c:if test="${member.hasClub}">
          <a href="${ctx}/com/team/detail.do?club_num=${member.clubNum}">
            소속팀 상세 →
          </a>
        </c:if>
      </div>
    </article>

  </aside>
</section>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>