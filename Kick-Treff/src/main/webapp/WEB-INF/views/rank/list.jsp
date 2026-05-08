<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   COM-RANK-LIST · rank/list.jsp
   랭킹 페이지 (개인/팀 통합)
   URL: /com/rank/list.do

   특징:
     - 로그인 여부와 무관하게 접근 가능
     - 개인 랭킹 / 팀 랭킹 탭
     - 종목, 지표, 기간 필터
     - TOP 3 포디움 + 랭킹 테이블 + 우측 티어/랭킹 안내 패널

   Controller에서 넘길 수 있는 값:
     - playerRanks : 개인 랭킹 리스트
     - teamRanks   : 팀 랭킹 리스트
     - myRank      : 로그인 사용자 본인 랭킹 요약
     - totalCount  : 전체 랭킹 수
     - pagingHtml  : 페이징 HTML
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="랭킹" />
<c:set var="activeNav" value="rank" />
<c:set var="pageCss"   value="rank-list.css" />

<c:set var="rankType" value="${empty param.type ? 'player' : param.type}" />
<c:set var="sport"    value="${empty param.sport ? 'all' : param.sport}" />
<c:set var="metric"   value="${empty param.metric ? (rankType eq 'team' ? 'teamScore' : 'goal') : param.metric}" />
<c:set var="period"   value="${empty param.period ? 'all' : param.period}" />

<c:choose>
  <c:when test="${rankType eq 'team'}">
    <c:set var="ranks" value="${teamRanks}" />
    <c:set var="tableTitle" value="TEAM RANKING" />
  </c:when>
  <c:otherwise>
    <c:set var="ranks" value="${playerRanks}" />
    <c:set var="tableTitle" value="PLAYER RANKING" />
  </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="rk-page">

  <%-- LEFT FILTER --%>
  <aside class="rk-left">
    <div class="rk-left-head">
      <div class="rk-left-kicker">RANK FILTER</div>
      <div class="rk-left-title">랭킹 조건</div>
      <p class="rk-left-desc">종목, 지표, 기간을 선택해 개인과 팀 랭킹을 확인하세요.</p>
    </div>

    <form class="rk-filter" method="get" action="${ctx}/com/rank/list.do">
      <input type="hidden" name="type" value="${rankType}" />

      <div class="rk-fg">
        <div class="rk-fg-label"><span class="dot"></span>종목</div>
        <div class="rk-chip-grid">
          <label class="rk-chip ${sport eq 'all' ? 'on' : ''}">
            <input type="radio" name="sport" value="all" ${sport eq 'all' ? 'checked' : ''}>전체
          </label>
          <label class="rk-chip ${sport eq 'soccer' ? 'on' : ''}">
            <input type="radio" name="sport" value="soccer" ${sport eq 'soccer' ? 'checked' : ''}>축구
          </label>
          <label class="rk-chip ${sport eq 'futsal' ? 'on' : ''}">
            <input type="radio" name="sport" value="futsal" ${sport eq 'futsal' ? 'checked' : ''}>풋살
          </label>
        </div>
      </div>

      <div class="rk-fg">
        <div class="rk-fg-label"><span class="dot"></span>지표</div>

        <c:choose>
          <c:when test="${rankType eq 'team'}">
            <select class="rk-select" name="metric">
              <option value="winRate"   ${metric eq 'winRate' ? 'selected' : ''}>승률</option>
              <option value="goal"      ${metric eq 'goal' ? 'selected' : ''}>총득점</option>
              <option value="avgGoal"   ${metric eq 'avgGoal' ? 'selected' : ''}>평균득점</option>
              <option value="teamScore" ${metric eq 'teamScore' ? 'selected' : ''}>팀점수</option>
              <option value="played"    ${metric eq 'played' ? 'selected' : ''}>경기수</option>
            </select>
          </c:when>
          <c:otherwise>
            <select class="rk-select" name="metric">
              <option value="goal"      ${metric eq 'goal' ? 'selected' : ''}>골</option>
              <option value="assist"    ${metric eq 'assist' ? 'selected' : ''}>어시스트</option>
              <option value="point"     ${metric eq 'point' ? 'selected' : ''}>득점포인트</option>
              <option value="manner"    ${metric eq 'manner' ? 'selected' : ''}>매너</option>
              <option value="mom"       ${metric eq 'mom' ? 'selected' : ''}>MOM 횟수</option>
            </select>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="rk-fg">
        <div class="rk-fg-label"><span class="dot"></span>기간</div>
        <select class="rk-select" name="period">
          <option value="all"     ${period eq 'all' ? 'selected' : ''}>전체</option>
          <option value="quarter" ${period eq 'quarter' ? 'selected' : ''}>이번 분기</option>
          <option value="year"    ${period eq 'year' ? 'selected' : ''}>올해</option>
        </select>
      </div>

      <button class="rk-filter-btn" type="submit">필터 적용</button>
    </form>

    <div class="rk-left-note">
      <div class="note-title">집계 기준</div>
      <ul>
        <li>팀간 매치 완료 데이터 기준</li>
        <li>동률인 경우 경기 수, 최근 기록순 보정</li>
        <li>해체 팀은 팀 랭킹에서 제외</li>
      </ul>
    </div>
  </aside>

  <%-- MAIN --%>
  <main class="rk-main">

    <div class="rk-topbar">
      <div>
        <div class="rk-kicker">COM · RANK</div>
        <h1 class="rk-title">RANKING <span class="invert">BOARD</span></h1>
        <p class="rk-desc">골, 어시스트, 팀 점수, 매너 점수까지 KICK-TREFF의 모든 기록을 한눈에 확인하세요.</p>
      </div>
      <div class="rk-count">
        총 <span class="n"><c:out value="${empty totalCount ? 128 : totalCount}" /></span>명/팀
      </div>
    </div>

    <%-- TYPE TABS --%>
    <div class="rk-type-tabs">
      <a class="rk-type-tab ${rankType eq 'player' ? 'on' : ''}"
         href="${ctx}/com/rank/list.do?type=player&sport=${sport}&metric=goal&period=${period}">
        개인 랭킹
      </a>
      <a class="rk-type-tab ${rankType eq 'team' ? 'on' : ''}"
         href="${ctx}/com/rank/list.do?type=team&sport=${sport}&metric=teamScore&period=${period}">
        팀 랭킹
      </a>
    </div>

    <%-- PODIUM --%>
    <section class="rk-podium">
      <div class="rk-podium-card second">
        <div class="rk-podium-rank">02</div>
        <div class="rk-avatar silver">박</div>
        <div class="rk-podium-name">
          <c:choose>
            <c:when test="${rankType eq 'team'}">강남 유나이티드</c:when>
            <c:otherwise>골든슈박지성</c:otherwise>
          </c:choose>
        </div>
        <div class="rk-podium-sub">
          <c:choose>
            <c:when test="${rankType eq 'team'}">서울 강남구 · 71%</c:when>
            <c:otherwise>강남 유나이티드 · 19골</c:otherwise>
          </c:choose>
        </div>
      </div>

      <div class="rk-podium-card first">
        <div class="rk-crown">♛</div>
        <div class="rk-podium-rank">01</div>
        <div class="rk-avatar gold">최</div>
        <div class="rk-podium-name">
          <c:choose>
            <c:when test="${rankType eq 'team'}">서울 FC</c:when>
            <c:otherwise>축구왕최강자</c:otherwise>
          </c:choose>
        </div>
        <div class="rk-podium-sub">
          <c:choose>
            <c:when test="${rankType eq 'team'}">서울 중구 · 82%</c:when>
            <c:otherwise>서울 FC · 23골</c:otherwise>
          </c:choose>
        </div>
      </div>

      <div class="rk-podium-card third">
        <div class="rk-podium-rank">03</div>
        <div class="rk-avatar bronze">이</div>
        <div class="rk-podium-name">
          <c:choose>
            <c:when test="${rankType eq 'team'}">번개 풋살</c:when>
            <c:otherwise>스트라이커이동국</c:otherwise>
          </c:choose>
        </div>
        <div class="rk-podium-sub">
          <c:choose>
            <c:when test="${rankType eq 'team'}">경기 성남시 · 64%</c:when>
            <c:otherwise>번개 풋살 · 15골</c:otherwise>
          </c:choose>
        </div>
      </div>
    </section>

    <%-- MY RANK --%>
    <c:if test="${not empty sessionScope.loginUser}">
      <section class="rk-my-card">
        <div class="rk-my-left">
          <div class="rk-my-label">MY RANK</div>
          <div class="rk-my-title">
            <c:out value="${empty myRank.nickname ? sessionScope.loginUser.nickname : myRank.nickname}" />님의 현재 순위
          </div>
        </div>
        <div class="rk-my-stat">
          <span class="rk-my-rank"><c:out value="${empty myRank.rank ? '-' : myRank.rank}" /></span>
          <span class="rk-my-unit">위</span>
        </div>
        <a class="rk-my-link" href="${ctx}/user/mypage/stats.do">내 스탯 보기 →</a>
      </section>
    </c:if>

    <%-- TABLE --%>
    <section class="rk-table-panel">
      <div class="rk-table-head">
        <div>
          <div class="rk-table-kicker"><c:out value="${tableTitle}" /></div>
          <h2 class="rk-table-title">
            <c:choose>
              <c:when test="${rankType eq 'team'}">팀 랭킹</c:when>
              <c:otherwise>개인 랭킹</c:otherwise>
            </c:choose>
          </h2>
        </div>
        <div class="rk-table-meta">
          <span>${sport eq 'all' ? '전체 종목' : sport eq 'soccer' ? '축구' : '풋살'}</span>
          <span>·</span>
          <span>${period eq 'all' ? '전체 기간' : period eq 'quarter' ? '이번 분기' : '올해'}</span>
        </div>
      </div>

      <div class="rk-table-wrap">
        <c:choose>
          <c:when test="${rankType eq 'team'}">
            <table class="rk-table">
              <thead>
                <tr>
                  <th class="c-rank">순위</th>
                  <th>팀</th>
                  <th class="c-region">지역</th>
                  <th class="c-small">팀원</th>
                  <th class="c-small">경기</th>
                  <th class="c-score">지표</th>
                  <th class="c-avg">승률</th>
                </tr>
              </thead>
              <tbody>
                <c:choose>
                  <c:when test="${empty ranks}">
                    <tr class="top-row">
                      <td class="c-rank"><span class="rank-num top">1</span></td>
                      <td>
                        <a class="rk-team" href="${ctx}/com/team/detail.do?clubNum=1">
                          <span class="team-logo">⚽</span>
                          <span><strong>서울 FC</strong><em>DIAMOND</em></span>
                        </a>
                      </td>
                      <td class="c-region">서울 중구</td>
                      <td class="c-small">18</td>
                      <td class="c-small">48</td>
                      <td class="c-score">246</td>
                      <td class="c-avg hi">82%</td>
                    </tr>
                    <tr class="top-row">
                      <td class="c-rank"><span class="rank-num top">2</span></td>
                      <td><a class="rk-team" href="${ctx}/com/team/detail.do?clubNum=2"><span class="team-logo">🛡</span><span><strong>강남 유나이티드</strong><em>PLATINUM</em></span></a></td>
                      <td class="c-region">서울 강남구</td>
                      <td class="c-small">21</td>
                      <td class="c-small">41</td>
                      <td class="c-score">201</td>
                      <td class="c-avg hi">71%</td>
                    </tr>
                    <tr>
                      <td class="c-rank"><span class="rank-num">3</span></td>
                      <td><a class="rk-team" href="${ctx}/com/team/detail.do?clubNum=3"><span class="team-logo">⚡</span><span><strong>번개 풋살</strong><em>GOLD</em></span></a></td>
                      <td class="c-region">경기 성남시</td>
                      <td class="c-small">12</td>
                      <td class="c-small">36</td>
                      <td class="c-score">168</td>
                      <td class="c-avg">64%</td>
                    </tr>
                    <tr>
                      <td class="c-rank"><span class="rank-num">4</span></td>
                      <td><a class="rk-team" href="${ctx}/com/team/detail.do?clubNum=4"><span class="team-logo">🦅</span><span><strong>독수리 FC</strong><em>SILVER</em></span></a></td>
                      <td class="c-region">서울 마포구</td>
                      <td class="c-small">16</td>
                      <td class="c-small">29</td>
                      <td class="c-score">132</td>
                      <td class="c-avg">58%</td>
                    </tr>
                    <tr>
                      <td class="c-rank"><span class="rank-num">5</span></td>
                      <td><a class="rk-team" href="${ctx}/com/team/detail.do?clubNum=5"><span class="team-logo">🔥</span><span><strong>한강 FC</strong><em>SILVER</em></span></a></td>
                      <td class="c-region">서울 용산구</td>
                      <td class="c-small">15</td>
                      <td class="c-small">26</td>
                      <td class="c-score">118</td>
                      <td class="c-avg">54%</td>
                    </tr>
                  </c:when>
                  <c:otherwise>
                    <c:forEach var="t" items="${ranks}" varStatus="st">
                      <tr class="${st.index lt 2 ? 'top-row' : ''}">
                        <td class="c-rank"><span class="rank-num ${t.rank le 3 ? 'top' : ''}"><c:out value="${t.rank}" /></span></td>
                        <td>
                          <a class="rk-team" href="${ctx}/com/team/detail.do?clubNum=${t.clubNum}">
                            <span class="team-logo"><c:out value="${empty t.logoText ? '⚽' : t.logoText}" /></span>
                            <span><strong><c:out value="${t.clubName}" /></strong><em><c:out value="${t.tierLabel}" /></em></span>
                          </a>
                        </td>
                        <td class="c-region"><c:out value="${t.region}" /></td>
                        <td class="c-small"><fmt:formatNumber value="${t.memberCount}" /></td>
                        <td class="c-small"><fmt:formatNumber value="${t.playedCount}" /></td>
                        <td class="c-score"><fmt:formatNumber value="${t.metricValue}" /></td>
                        <td class="c-avg ${t.winRate ge 70 ? 'hi' : ''}"><c:out value="${t.winRate}" />%</td>
                      </tr>
                    </c:forEach>
                  </c:otherwise>
                </c:choose>
              </tbody>
            </table>
          </c:when>

          <c:otherwise>
            <table class="rk-table">
              <thead>
                <tr>
                  <th class="c-rank">순위</th>
                  <th>선수</th>
                  <th class="c-club">소속팀</th>
                  <th class="c-tier">티어</th>
                  <th class="c-small">경기</th>
                  <th class="c-score">지표</th>
                  <th class="c-avg">평균</th>
                </tr>
              </thead>
              <tbody>
                <c:choose>
                  <c:when test="${empty ranks}">
                    <tr class="top-row">
                      <td class="c-rank"><span class="rank-num top">1</span></td>
                      <td><a class="rk-player" href="${ctx}/com/user/profile.do?nickname=축구왕최강자"><span class="player-av lime">최</span><strong>축구왕최강자</strong></a></td>
                      <td class="c-club">서울 FC</td>
                      <td class="c-tier"><span class="tier-badge diamond">DIAMOND</span></td>
                      <td class="c-small">48</td>
                      <td class="c-score">23</td>
                      <td class="c-avg hi">0.48</td>
                    </tr>
                    <tr class="top-row">
                      <td class="c-rank"><span class="rank-num top">2</span></td>
                      <td><a class="rk-player" href="${ctx}/com/user/profile.do?nickname=골든슈박지성"><span class="player-av">박</span><strong>골든슈박지성</strong></a></td>
                      <td class="c-club">강남 유나이티드</td>
                      <td class="c-tier"><span class="tier-badge platinum">PLATINUM</span></td>
                      <td class="c-small">41</td>
                      <td class="c-score">19</td>
                      <td class="c-avg hi">0.46</td>
                    </tr>
                    <tr>
                      <td class="c-rank"><span class="rank-num top">3</span></td>
                      <td><a class="rk-player" href="${ctx}/com/user/profile.do?nickname=스트라이커이동국"><span class="player-av">이</span><strong>스트라이커이동국</strong></a></td>
                      <td class="c-club">번개 풋살</td>
                      <td class="c-tier"><span class="tier-badge gold">GOLD</span></td>
                      <td class="c-small">36</td>
                      <td class="c-score">15</td>
                      <td class="c-avg">0.42</td>
                    </tr>
                    <tr>
                      <td class="c-rank"><span class="rank-num">4</span></td>
                      <td><a class="rk-player" href="${ctx}/com/user/profile.do?nickname=정중앙정가운데"><span class="player-av">정</span><strong>정중앙정가운데</strong></a></td>
                      <td class="c-club">한강 FC</td>
                      <td class="c-tier"><span class="tier-badge silver">SILVER</span></td>
                      <td class="c-small">32</td>
                      <td class="c-score">11</td>
                      <td class="c-avg">0.34</td>
                    </tr>
                    <tr>
                      <td class="c-rank"><span class="rank-num">5</span></td>
                      <td><a class="rk-player" href="${ctx}/com/user/profile.do?nickname=윙어윤석민"><span class="player-av">윤</span><strong>윙어윤석민</strong></a></td>
                      <td class="c-club">마포킥</td>
                      <td class="c-tier"><span class="tier-badge bronze">BRONZE</span></td>
                      <td class="c-small">25</td>
                      <td class="c-score">9</td>
                      <td class="c-avg">0.36</td>
                    </tr>
                  </c:when>
                  <c:otherwise>
                    <c:forEach var="p" items="${ranks}" varStatus="st">
                      <tr class="${st.index lt 2 ? 'top-row' : ''} ${not empty myRank and myRank.userNum eq p.userNum ? 'me' : ''}">
                        <td class="c-rank"><span class="rank-num ${p.rank le 3 ? 'top' : ''}"><c:out value="${p.rank}" /></span></td>
                        <td>
                          <a class="rk-player" href="${ctx}/com/user/profile.do?userNum=${p.userNum}">
                            <span class="player-av ${p.rank eq 1 ? 'lime' : ''}"><c:out value="${fn:substring(p.nickname,0,1)}" /></span>
                            <strong><c:out value="${p.nickname}" /></strong>
                          </a>
                        </td>
                        <td class="c-club"><c:out value="${empty p.clubName ? '무소속' : p.clubName}" /></td>
                        <td class="c-tier"><span class="tier-badge ${fn:toLowerCase(empty p.tierLabel ? 'unranked' : p.tierLabel)}"><c:out value="${empty p.tierLabel ? 'UNRANKED' : p.tierLabel}" /></span></td>
                        <td class="c-small"><fmt:formatNumber value="${p.playedCount}" /></td>
                        <td class="c-score"><fmt:formatNumber value="${p.metricValue}" /></td>
                        <td class="c-avg ${p.average ge 0.45 ? 'hi' : ''}"><c:out value="${p.average}" /></td>
                      </tr>
                    </c:forEach>
                  </c:otherwise>
                </c:choose>
              </tbody>
            </table>
          </c:otherwise>
        </c:choose>
      </div>

      <c:choose>
        <c:when test="${not empty pagingHtml}">
          <div class="rk-pager-wrap">${pagingHtml}</div>
        </c:when>
        <c:otherwise>
          <div class="rk-pager">
            <a class="rk-page-btn disabled" href="#">‹</a>
            <a class="rk-page-btn on" href="#">1</a>
            <a class="rk-page-btn" href="#">2</a>
            <a class="rk-page-btn" href="#">3</a>
            <a class="rk-page-btn" href="#">4</a>
            <a class="rk-page-btn" href="#">5</a>
            <a class="rk-page-btn" href="#">›</a>
          </div>
        </c:otherwise>
      </c:choose>
    </section>
  </main>

  <%-- RIGHT --%>
  <aside class="rk-right">
    <section class="rk-side-section">
      <h2 class="rk-side-title">랭킹 가이드</h2>
      <div class="rk-guide-card">
        <div class="rk-guide-icon">🏆</div>
        <div class="rk-guide-title">기록 기반 랭킹</div>
        <p>완료된 팀간 매치의 골, 어시스트, MOM, 매너 투표 데이터를 기준으로 산정됩니다.</p>
      </div>
    </section>

    <section class="rk-side-section">
      <h2 class="rk-side-title">티어 구간</h2>
      <div class="rk-tier-list">
        <div class="rk-tier-row"><span class="dot bronze"></span><span>BRONZE</span><em>1 ~ 49</em></div>
        <div class="rk-tier-row"><span class="dot silver"></span><span>SILVER</span><em>50 ~ 99</em></div>
        <div class="rk-tier-row"><span class="dot gold"></span><span>GOLD</span><em>100 ~ 149</em></div>
        <div class="rk-tier-row"><span class="dot platinum"></span><span>PLATINUM</span><em>150 ~ 199</em></div>
        <div class="rk-tier-row"><span class="dot diamond"></span><span>DIAMOND</span><em>200+</em></div>
      </div>
    </section>

    <section class="rk-side-section">
      <h2 class="rk-side-title">이번 주 HOT</h2>
      <div class="rk-hot-list">
        <a class="rk-hot-item" href="#">
          <span class="hot-rank">1</span>
          <span class="hot-body"><strong>축구왕최강자</strong><em>이번 주 MOM 3회</em></span>
        </a>
        <a class="rk-hot-item" href="#">
          <span class="hot-rank">2</span>
          <span class="hot-body"><strong>서울 FC</strong><em>최근 5경기 무패</em></span>
        </a>
        <a class="rk-hot-item" href="#">
          <span class="hot-rank">3</span>
          <span class="hot-body"><strong>매너왕박지성</strong><em>매너 점수 +12</em></span>
        </a>
      </div>
    </section>

    <section class="rk-side-section">
      <a class="rk-cta" href="${ctx}/com/match/list.do">
        <span>기록을 올리고 싶다면?</span>
        <strong>매치 찾기 →</strong>
      </a>
    </section>
  </aside>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
