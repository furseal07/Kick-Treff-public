<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-MYP-01 · users/myPage.jsp
   마이페이지 프로필 조회
   URL: /user/mypage.do
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="마이페이지" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="mypage" />
<c:set var="pageCss"    value="mypage.css" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<c:set var="profileInitial" value="K" />
<c:if test="${not empty mypage.nickname}">
  <c:set var="profileInitial" value="${fn:substring(mypage.nickname, 0, 1)}" />
</c:if>

<div class="myp-page">

  <%-- 헤더 --%>
  <section class="myp-hero">
    <div class="myp-hero-main">
      <div class="myp-eyebrow">USR · MY PAGE</div>
      <h1 class="myp-title">
        <span class="hl"><c:out value="${mypage.nickname}"/></span> 님의 프로필
      </h1>
      <p class="myp-desc">
        가입 정보, 포지션, 소속 클럽, 개인 누적 스탯을 확인합니다.
      </p>

      <div class="myp-tags">
        <span class="myp-tag tier-${fn:toLowerCase(mypage.tierLabel)}">
          🏅 <c:out value="${mypage.tierLabel}"/>
        </span>
        <span class="myp-tag">🦺 주 포지션 <c:out value="${mypage.primaryPosition}"/></span>
        <span class="myp-tag">🔐 <c:out value="${mypage.statusLabel}"/></span>
      </div>
    </div>

    <div class="myp-profile-card">
      <c:choose>
        <c:when test="${not empty mypage.profileImage}">
          <div class="myp-avatar image" style="background-image:url('${ctx}/${mypage.profileImage}')"></div>
        </c:when>
        <c:otherwise>
          <div class="myp-avatar"><c:out value="${profileInitial}"/></div>
        </c:otherwise>
      </c:choose>
      <div class="myp-profile-name"><c:out value="${mypage.nickname}"/></div>
      <div class="myp-profile-id">@<c:out value="${mypage.loginId}"/></div>
      <div class="myp-profile-role"><c:out value="${mypage.roleLabel}"/></div>
    </div>
  </section>

  <%-- 빠른 액션 --%>
  <section class="myp-actions">
    <a class="myp-action primary" href="${ctx}/user/mypage/updateForm.do">
      <span class="ic">✎</span>
      <span>프로필 수정</span>
    </a>
    <a class="myp-action" href="${ctx}/users/mypage/passwordForm.do">
      <span class="ic">🔒</span>
      <span>비밀번호 변경</span>
    </a>
    <a class="myp-action" href="${ctx}/user/mypage/stats.do">
      <span class="ic">📊</span>
      <span>개인 스탯</span>
    </a>
    <a class="myp-action" href="${ctx}/user/mypage/matches.do">
      <span class="ic">⚽</span>
      <span>경기 이력</span>
    </a>
  </section>

  <%-- 본문 2단 --%>
  <section class="myp-grid">

    <div class="myp-left">
      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">기본 정보</div>
        </div>
        <div class="myp-info-list">
          <div class="myp-info-row">
            <div class="label">아이디</div>
            <div class="value mono"><c:out value="${mypage.loginId}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">이름</div>
            <div class="value"><c:out value="${mypage.name}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">닉네임</div>
            <div class="value"><c:out value="${mypage.nickname}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">성별</div>
            <div class="value"><c:out value="${mypage.genderLabel}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">생년월일</div>
            <div class="value">
              <fmt:formatDate value="${mypage.birthDate}" pattern="yyyy.MM.dd"/>
            </div>
          </div>
          <div class="myp-info-row">
            <div class="label">가입일</div>
            <div class="value">
              <fmt:formatDate value="${mypage.createdAt}" pattern="yyyy.MM.dd"/>
            </div>
          </div>
        </div>
      </div>

      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">연락처 및 주소</div>
        </div>
        <div class="myp-info-list">
          <div class="myp-info-row">
            <div class="label">이메일</div>
            <div class="value"><c:out value="${mypage.email}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">전화번호</div>
            <div class="value"><c:out value="${mypage.phone}"/></div>
          </div>
          <div class="myp-info-row address">
            <div class="label">주소</div>
            <div class="value">
              [<c:out value="${mypage.zipcode}"/>]
              <c:out value="${mypage.addressBasic}"/>
              <c:if test="${not empty mypage.addressDetail}">
                <br><span class="sub"><c:out value="${mypage.addressDetail}"/></span>
              </c:if>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div class="myp-right">
      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">포지션</div>
        </div>
        <div class="position-box">
          <div class="pos-main">
            <div class="pos-label">주 포지션</div>
            <div class="pos-code"><c:out value="${mypage.primaryPosition}"/></div>
          </div>
          <div class="pos-sub">
            <div class="pos-label">부 포지션</div>
            <div class="pos-sub-text"><c:out value="${mypage.subPositionText}"/></div>
          </div>
        </div>
      </div>

      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">소속 클럽</div>
        </div>
        <c:choose>
          <c:when test="${not empty mypage.clubNum and mypage.clubNum > 0}">
            <a class="club-card" href="${ctx}/com/team/detail.do?clubNum=${mypage.clubNum}">
              <div class="club-logo">⚽</div>
              <div class="club-body">
                <div class="club-name"><c:out value="${mypage.clubName}"/></div>
                <div class="club-meta">
                  <span><c:out value="${mypage.clubRegion}"/></span>
                  <span>·</span>
                  <span><c:out value="${mypage.clubRoleLabel}"/></span>
                </div>
              </div>
              <div class="club-arrow">›</div>
            </a>
          </c:when>
          <c:otherwise>
            <div class="myp-empty mini">
              <div class="empty-icon">?</div>
              <div class="empty-title">소속 클럽 없음</div>
              <div class="empty-desc">클럽을 찾거나 새 클럽을 생성해보세요.</div>
              <div class="empty-actions">
                <a href="${ctx}/user/team/list.do">클럽 찾기</a>
                <a href="${ctx}/user/team/createForm.do">클럽 생성</a>
              </div>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </section>

  <%-- 스탯 --%>
  <section class="myp-stat-panel">
    <div class="myp-panel-head">
      <div class="myp-panel-title">개인 종합 스탯</div>
      <a class="myp-more" href="${ctx}/user/mypage/stats.do">상세 스탯 →</a>
    </div>

    <div class="myp-stats">
      <div class="myp-stat">
        <div class="stat-label">경기 수</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.playedCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">승률</div>
        <div class="stat-value lime">${mypage.winRate}<span>%</span></div>
        <div class="stat-sub">${mypage.winCount}승 ${mypage.drawCount}무 ${mypage.loseCount}패</div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">골</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.goalCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">어시스트</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.assistCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">MOM</div>
        <div class="stat-value amber"><fmt:formatNumber value="${mypage.momCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">매너점수</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.mannerScore}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">티어 점수</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.tierScore}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">포인트</div>
        <div class="stat-value lime"><fmt:formatNumber value="${mypage.pointBalance}" pattern="#,###"/><span>P</span></div>
      </div>
    </div>
  </section>

  <section class="myp-guide">
    <div class="guide-item">
      <div class="guide-title">수정 가능 정보</div>
      <div class="guide-text">닉네임, 이메일, 전화번호, 주소, 프로필 이미지, 포지션은 프로필 수정에서 변경할 수 있습니다.</div>
    </div>
    <div class="guide-item">
      <div class="guide-title">수정 불가 정보</div>
      <div class="guide-text">이름, 아이디, 가입일, 티어 점수는 직접 수정할 수 없습니다.</div>
    </div>
    <div class="guide-item">
      <div class="guide-title">스탯 기준</div>
      <div class="guide-text">참석 상태의 완료 경기와 심판 기록 데이터를 기준으로 집계합니다.</div>
    </div>
  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
