<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="개인 상세 스탯" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="mypage-stats" />
<c:set var="pageCss"    value="mypage-stats.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<c:set var="profileInitial" value="${myStats.initial}" />
<c:set var="profileSrc" value="" />

<c:if test="${not empty myStats.profileImage}">
  <c:choose>
    <c:when test="${fn:startsWith(myStats.profileImage, 'http://') or fn:startsWith(myStats.profileImage, 'https://')}">
      <c:set var="profileSrc" value="${myStats.profileImage}" />
    </c:when>
    <c:when test="${fn:startsWith(myStats.profileImage, '/')}">
      <c:set var="profileSrc" value="${ctx}${myStats.profileImage}" />
    </c:when>
    <c:when test="${fn:startsWith(myStats.profileImage, 'upload/') or fn:startsWith(myStats.profileImage, 'uploads/')}">
      <c:set var="profileSrc" value="${ctx}/${myStats.profileImage}" />
    </c:when>
    <c:otherwise>
      <c:set var="profileSrc" value="${ctx}/upload/${myStats.profileImage}" />
    </c:otherwise>
  </c:choose>
</c:if>

<div class="mps-page">

  <section class="mps-hero">
    <div class="mps-hero-main">
      <div class="mps-avatar-wrap">
        <c:choose>
          <c:when test="${not empty profileSrc}">
            <img class="mps-avatar-img"
                 src="${profileSrc}"
                 alt="프로필 이미지"
                 onerror="this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;mps-avatar-default&quot;>${profileInitial}</div>');this.remove();">
          </c:when>
          <c:otherwise>
            <div class="mps-avatar-default"><c:out value="${profileInitial}"/></div>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="mps-hero-copy">
        <div class="mps-eyebrow">PERSONAL STATS</div>
        <h1 class="mps-title">
          <span><c:out value="${myStats.nickname}"/></span> 님의 상세 스탯
        </h1>
        <p class="mps-desc">
          심판이 등록한 완료 경기 기록을 기준으로 승무패, 공격 포인트, MOM, 매너 점수와 경기 이력을 확인합니다.
        </p>
        <div class="mps-tags">
          <span class="tier-badge ${myStats.tierClassName}"><c:out value="${myStats.tierLabel}"/></span>
          <span class="mps-tag">POSITION · <c:out value="${myStats.positionText}"/></span>
          <span class="mps-tag">CLUB · <c:out value="${myStats.displayClubName}"/></span>
        </div>
      </div>
    </div>

    <div class="mps-hero-side">
      <div class="mps-side-label">TIER SCORE</div>
      <div class="mps-side-value"><fmt:formatNumber value="${myStats.tierScore}" pattern="#,###"/></div>
      <div class="mps-side-sub">배치/승격 기준 점수</div>
    </div>
  </section>

  <section class="mps-summary-grid">
    <div class="mps-stat-card primary">
      <div class="mps-stat-label">MATCHES</div>
      <div class="mps-stat-value"><fmt:formatNumber value="${myStats.playedCount}" pattern="#,###"/></div>
      <div class="mps-stat-desc">완료 경기</div>
    </div>

    <div class="mps-stat-card winrate">
      <div class="mps-stat-label">WIN RATE</div>
      <div class="mps-stat-value">
        <fmt:formatNumber value="${myStats.winRate}" pattern="0.0"/><span>%</span>
      </div>
      <div class="mps-stat-desc">${myStats.winCount}승 ${myStats.drawCount}무 ${myStats.loseCount}패</div>
    </div>

    <div class="mps-stat-card goal">
      <div class="mps-stat-label">GOALS</div>
      <div class="mps-stat-value"><fmt:formatNumber value="${myStats.goalCount}" pattern="#,###"/></div>
      <div class="mps-stat-desc">
        경기당 <fmt:formatNumber value="${myStats.avgGoal}" pattern="0.00"/>골
      </div>
    </div>

    <div class="mps-stat-card assist">
      <div class="mps-stat-label">ASSISTS</div>
      <div class="mps-stat-value"><fmt:formatNumber value="${myStats.assistCount}" pattern="#,###"/></div>
      <div class="mps-stat-desc">
        경기당 <fmt:formatNumber value="${myStats.avgAssist}" pattern="0.00"/>개
      </div>
    </div>
  </section>

  <section class="mps-detail-grid">
    <div class="mps-panel">
      <div class="mps-panel-head">
        <div>
          <h2 class="mps-panel-title">종합 기록</h2>
          <p class="mps-panel-desc">개인 종합 스탯 항목입니다.</p>
        </div>
      </div>

      <div class="mps-metric-grid">
        <div class="mps-metric">
          <span class="mps-metric-label">득점 포인트</span>
          <strong><fmt:formatNumber value="${myStats.attackPoint}" pattern="#,###"/></strong>
          <small>골 + 어시스트</small>
        </div>
        <div class="mps-metric">
          <span class="mps-metric-label">MOM 횟수</span>
          <strong><fmt:formatNumber value="${myStats.momCount}" pattern="#,###"/></strong>
          <small>경기별 최다 득표 기준</small>
        </div>
        <div class="mps-metric">
          <span class="mps-metric-label">매너 점수</span>
          <strong><fmt:formatNumber value="${myStats.mannerScore}" pattern="#,###"/></strong>
          <small>매너 투표 누적</small>
        </div>
        <div class="mps-metric">
          <span class="mps-metric-label">경고 / 퇴장</span>
          <strong>${myStats.yellowCards} / ${myStats.redCards}</strong>
          <small>심판 기록 기준</small>
        </div>
      </div>
    </div>

    <div class="mps-panel mps-record-panel">
      <div class="mps-panel-head">
        <div>
          <h2 class="mps-panel-title">승무패 요약</h2>
          <p class="mps-panel-desc">참석 확정 + 완료 경기만 집계합니다.</p>
        </div>
      </div>

      <div class="mps-record-row">
        <div class="mps-record-item win">
          <strong>${myStats.winCount}</strong>
          <span>승</span>
        </div>
        <div class="mps-record-item draw">
          <strong>${myStats.drawCount}</strong>
          <span>무</span>
        </div>
        <div class="mps-record-item lose">
          <strong>${myStats.loseCount}</strong>
          <span>패</span>
        </div>
      </div>

      <div class="mps-ratio-bar">
        <c:choose>
          <c:when test="${myStats.playedCount > 0}">
            <span class="win" style="width:${myStats.winCount * 100 / myStats.playedCount}%"></span>
            <span class="draw" style="width:${myStats.drawCount * 100 / myStats.playedCount}%"></span>
            <span class="lose" style="width:${myStats.loseCount * 100 / myStats.playedCount}%"></span>
          </c:when>
          <c:otherwise>
            <span class="empty" style="width:100%"></span>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="mps-note">
        평균 공격 포인트
        <strong><fmt:formatNumber value="${myStats.avgAttackPoint}" pattern="0.00"/></strong> / 경기
      </div>
    </div>
  </section>

  <section class="mps-panel mps-history" id="match-history">
    <div class="mps-panel-head">
      <div>
        <h2 class="mps-panel-title">경기 이력</h2>
        <p class="mps-panel-desc">최신 완료 경기순 · 10건씩 표시</p>
      </div>
      <div class="mps-count-badge">
        <fmt:formatNumber value="${historyCount}" pattern="#,###"/> MATCHES
      </div>
    </div>

    <c:choose>
      <c:when test="${empty historyList}">
        <div class="mps-empty">
          <div class="mps-empty-icon">⚽</div>
          <div class="mps-empty-title">경기 이력이 없습니다</div>
          <div class="mps-empty-desc">완료 경기와 심판 기록이 등록되면 이곳에 표시됩니다.</div>
        </div>
      </c:when>

      <c:otherwise>
        <div class="mps-table-wrap">
          <table class="mps-table">
            <thead>
              <tr>
                <th>경기일</th>
                <th>경기</th>
                <th>상대팀</th>
                <th>스코어</th>
                <th>결과</th>
                <th>골</th>
                <th>어시</th>
                <th>MOM</th>
                <th>상세</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="h" items="${historyList}">
                <tr class="mps-click-row" onclick="location.href='${ctx}/com/match/detail.do?match_num=${h.matchNum}'">
                  <td class="date-cell">
                    <strong><fmt:formatDate value="${h.matchDate}" pattern="yyyy.MM.dd"/></strong>
                    <span><c:out value="${h.resTime}"/></span>
                  </td>
                  <td>
                    <div class="match-title"><c:out value="${h.matchTitle}"/></div>
                    <div class="match-meta">
                      <c:out value="${h.sportLabel}"/> · <c:out value="${h.stadiumName}"/>
                    </div>
                  </td>
                  <td>
                    <div class="opponent"><c:out value="${h.opponentClubName}"/></div>
                    <div class="match-meta">
                      <c:out value="${h.homeClubName}"/> vs <c:out value="${h.awayClubName}"/>
                    </div>
                  </td>
                  <td class="score-cell"><c:out value="${h.scoreLabel}"/></td>
                  <td>
                    <span class="mps-result ${fn:toLowerCase(h.resultCode)}">
                      <c:out value="${h.resultLabel}"/>
                    </span>
                  </td>
                  <td class="num-cell"><fmt:formatNumber value="${h.goal}" pattern="#,###"/></td>
                  <td class="num-cell"><fmt:formatNumber value="${h.assist}" pattern="#,###"/></td>
                  <td>
                    <c:choose>
                      <c:when test="${h.mom}">
                        <span class="mps-mom on">MOM</span>
                      </c:when>
                      <c:otherwise>
                        <span class="mps-mom off">-</span>
                      </c:otherwise>
                    </c:choose>
                  </td>
                  <td>
                    <a class="mps-link" href="${ctx}/com/match/detail.do?match_num=${h.matchNum}">보기</a>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>

        <div class="mps-pagination">
          ${pagingHtml}
        </div>
      </c:otherwise>
    </c:choose>
  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>