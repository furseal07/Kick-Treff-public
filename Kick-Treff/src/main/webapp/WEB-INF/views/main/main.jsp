<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   COM-MAIN · com/main.jsp
   메인 페이지 (랜딩, 풀폭 1280)
   URL: /com/main.do

   섹션:
     1. HERO        — 큰 제목 + 지난 매치 결과 + 통계 (좌:타이틀 / 우:위젯)
     2. RANKING     — TOP 10 + 경기 일정 (좌 30 / 우 70)
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="홈" />
<c:set var="activeNav" value="home" />
<c:set var="pageCss"   value="main.css" />
<c:set var="pOption" value="${empty param.option ? 'goal' : param.option}" />
<c:set var="MainOption" value="${empty param.moption ? 'individual' : param.moption }"/>

<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="mp-page">

  <%-- ══════════════════════════════════════════════════════════════
       1. HERO 영역
       ══════════════════════════════════════════════════════════════ --%>
  <section class="mp-hero">
    <%-- 좌측: 빅 타이틀 + CTA --%>
    <div class="mp-hero-left">
      <div class="mp-hero-eyebrow">
        <span class="dash"></span>
        아마추어 · 축구 · 풋살 플랫폼
      </div>
      <h1 class="mp-hero-title">
        <span class="mp-line"><span class="hl">FOOTBALL</span></span>
        <span class="mp-line"><span class="hl">MATCHING</span></span>
        <span class="mp-line">PLATFORM</span>
      </h1>
      <p class="mp-hero-desc">
        팀 생성부터 매칭, 경기 기록, 랭킹까지.<br>
        아마추어 축구의 모든 것을 하나의 플랫폼에서.
      </p>
      <div class="mp-hero-ctas">

        <c:choose>
        	<%-- 비로그인 상태 --%>
        	<c:when test="${empty sessionScope.loginUser}">
        		<a class="mp-btn-start" href="${ctx}/users/loginUserForm.do" onclick="alert('로그인 후 이용 가능합니다.');">
        			▶ &nbsp;시작하기
        		</a>
        	</c:when>
        	
        	<%-- 로그인 상태 --%>
        	<c:otherwise>
        		<a class="mp-btn-start" href="${ctx}/com/match/list.do">
        			▶ &nbsp;시작하기
        		</a>
        	</c:otherwise>
        </c:choose>
        <a class="mp-btn-about" href="${ctx}/com/about.do">
          서비스 소개
        </a>
      </div>
    </div>

    <%-- 우측: 지난 매치 위젯 + 통계 --%>
    <div class="mp-hero-right">

      <%-- 지난 MATCH 결과 --%>
      <%-- 지난 MATCH 결과 캐러셀 --%>
<div class="mp-last-match mp-carousel-wrap">
  <div class="mp-lm-header">
    <span class="mp-lm-icon">🏆</span>
    <span class="mp-lm-title">지난 MATCH 결과</span>
    <div class="mp-carousel-nav">
      <button class="mp-carousel-btn" id="carouselPrev" aria-label="이전">&#8249;</button>
      <span class="mp-carousel-indicator" id="carouselIndicator"></span>
      <button class="mp-carousel-btn" id="carouselNext" aria-label="다음">&#8250;</button>
    </div>
  </div>

  <div class="mp-carousel-viewport">
    <div class="mp-carousel-track" id="carouselTrack">

      <c:forEach var="lm" items="${lastMatchList}">
        <div class="mp-carousel-slide">
          <div class="mp-lm-body">

            <%-- 홈팀 --%>
            <div class="mp-lm-team">
              <div class="mp-lm-tn"><c:out value="${lm.homeClubName}"/></div>
              <div class="mp-lm-logo">
                <c:choose>
                  <c:when test="${not empty lm.homeLogo}">
                    <c:set var="hLogo" value="${lm.homeLogo}" />
                    <c:choose>
                      <c:when test="${fn:startsWith(hLogo, 'http://') or fn:startsWith(hLogo, 'https://')}">
                        <img src="${hLogo}" alt="홈팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:when test="${fn:startsWith(hLogo, '/')}">
                        <img src="${ctx}${hLogo}" alt="홈팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:when test="${fn:startsWith(hLogo, 'upload/') or fn:startsWith(hLogo, 'uploads/')}">
                        <img src="${ctx}/${hLogo}" alt="홈팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:when test="${fn:endsWith(fn:toLowerCase(hLogo), '.jpg')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.jpeg')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.png')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.gif')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.webp')}">
                        <img src="${ctx}/upload/${hLogo}" alt="홈팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:otherwise><c:out value="${hLogo}" /></c:otherwise>
                    </c:choose>
                  </c:when>
                  <c:otherwise>⚽</c:otherwise>
                </c:choose>
              </div>
            </div>

            <%-- 스코어 --%>
            <div class="mp-lm-score">
              <span class="mp-lm-num">${lm.homeScore}</span>
              <span class="mp-lm-sep">:</span>
              <span class="mp-lm-num">${lm.awayScore}</span>
            </div>

            <%-- 어웨이팀 --%>
            <div class="mp-lm-team">
              <div class="mp-lm-tn"><c:out value="${lm.awayClubName}"/></div>
              <div class="mp-lm-logo">
                <c:choose>
                  <c:when test="${not empty lm.awayLogo}">
                    <c:set var="aLogo" value="${lm.awayLogo}" />
                    <c:choose>
                      <c:when test="${fn:startsWith(aLogo, 'http://') or fn:startsWith(aLogo, 'https://')}">
                        <img src="${aLogo}" alt="어웨이팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:when test="${fn:startsWith(aLogo, '/')}">
                        <img src="${ctx}${aLogo}" alt="어웨이팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:when test="${fn:startsWith(aLogo, 'upload/') or fn:startsWith(aLogo, 'uploads/')}">
                        <img src="${ctx}/${aLogo}" alt="어웨이팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:when test="${fn:endsWith(fn:toLowerCase(aLogo), '.jpg')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.jpeg')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.png')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.gif')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.webp')}">
                        <img src="${ctx}/upload/${aLogo}" alt="어웨이팀 로고"
                             style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                             onerror="this.parentElement.textContent='⚽';">
                      </c:when>
                      <c:otherwise><c:out value="${aLogo}" /></c:otherwise>
                    </c:choose>
                  </c:when>
                  <c:otherwise>⚽</c:otherwise>
                </c:choose>
              </div>
            </div>

          </div><%-- /mp-lm-body --%>
          <div class="mp-lm-footer">
            <c:out value="${lm.dateLabel}"/> · <c:out value="${lm.venueLabel}"/>
          </div>
        </div><%-- /mp-carousel-slide --%>
      </c:forEach>

    </div><%-- /mp-carousel-track --%>
  </div><%-- /mp-carousel-viewport --%>
</div><%-- /mp-last-match --%>

      <%-- 통계 카운터 (2분할) --%>
      <div class="mp-stats">
        <div class="mp-stat-card">
          <div class="mp-stat-value">${totalClubCount}</div>
          <div class="mp-stat-label">등록 팀</div>
        </div>
        <div class="mp-stat-card">
          <div class="mp-stat-value">${totalUserCount}</div> 
          <div class="mp-stat-label">플레이어</div>
        </div>
      </div>

    </div>
  </section>


  <%-- ══════════════════════════════════════════════════════════════
       2. RANKING + SCHEDULE 영역 (좌 30 / 우 70)
       ══════════════════════════════════════════════════════════════ --%>
  <section class="mp-grid">

    <%-- ─ 좌측: TOP 10 RANKING ─ --%>
    <div class="mp-panel mp-ranking">
      <div class="mp-panel-head">
        <div class="mp-panel-title">
          <span class="mp-rk-icon">🔥</span>
          TOP 10 <span class="mp-panel-sub">RANKING</span>
        </div>
      </div>

      <%-- 개인/팀 탭 --%>
      <div class="mp-rk-tabs">
        <button class="mp-rk-tab ${MainOption eq 'individual' ? 'on' : ''}" onclick="setOption2('individual')">개인</button>
        <button class="mp-rk-tab ${MainOption eq 'team' ? 'on' : ''}" onclick="setOption2('team')">팀</button>
      </div>

      <%-- 골/어시/MOM 탭 --%>
      <div class="mp-rk-stat-tabs">

  <button type="button"
          class="mp-rk-stab ${pOption eq 'goal' ? 'on' : ''}"
          onclick="setOption('goal')">
    골
  </button>

  <button type="button"
          class="mp-rk-stab ${pOption eq 'assist' ? 'on' : ''}"
          onclick="setOption('assist')">
    어시
  </button>

  <button type="button"
          class="mp-rk-stab ${pOption eq 'mom' ? 'on' : ''}"
          onclick="setOption('mom')">
    MOM
  </button>

</div>

      <%-- 랭킹 리스트 --%>
   <div class="mp-rk-list">

   			 <%-- 개인 랭킹 리스트 --%>
			<c:if test="${MainOption eq 'individual'}">
  				<%-- 골 랭킹 --%>
					  <c:if test="${pOption eq 'goal'}">
					    <c:forEach var="p" items="${rankingGoal}">
					      <a class="mp-rk-item"
					         href="${ctx}/user/profile.do?nickname=${p.nickName}">
					
					        <div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
					          <c:choose>
					           <c:when test="${p.rank == 1}"><span class="medal">🥇</span></c:when>
					           <c:when test="${p.rank == 2}"><span class="medal">🥈</span></c:when>
					           <c:when test="${p.rank == 3}"><span class="medal">🥉</span></c:when>
					            <c:otherwise>${p.rank}</c:otherwise>
					          </c:choose>
					        </div>
					
					        <div class="mp-rk-info">
					          <div class="mp-rk-name">${p.nickName}</div>
					          <div class="mp-rk-club">${p.clubName}</div>
					        </div>
					
					        <div class="mp-rk-score">${p.totalGoal}</div>
					      </a>
					    </c:forEach>
					  </c:if>
					
					
					  <%-- 어시 랭킹 --%>
					  <c:if test="${pOption eq 'assist'}">
					    <c:forEach var="p" items="${rankingAssist}">
					      <a class="mp-rk-item"
					         href="${ctx}/user/profile.do?nickname=${p.nickName}">
					
					        <div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
					          <c:choose>
					            <c:when test="${p.rank == 1}"><span class="medal">🥇</span></c:when>
					            <c:when test="${p.rank == 2}"><span class="medal">🥈</span></c:when>
					            <c:when test="${p.rank == 3}"><span class="medal">🥉</span></c:when>
					            <c:otherwise>${p.rank}</c:otherwise>
					          </c:choose>
					        </div>
					
					        <div class="mp-rk-info">
					          <div class="mp-rk-name">${p.nickName}</div>
					          <div class="mp-rk-club">${p.clubName}</div>
					        </div>
					
					        <div class="mp-rk-score">${p.assist_score}</div>
					      </a>
					    </c:forEach>
					  </c:if>
					  
					  <%-- MOM 랭킹 --%>
  <c:if test="${pOption eq 'mom'}">
    <c:forEach var="p" items="${rankingMom}">
      <a class="mp-rk-item"
         href="${ctx}/user/profile.do?nickname=${p.nickName}">

        <div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
          <c:choose>
            <c:when test="${p.rank == 1}"><span class="medal">🥇</span></c:when>
            <c:when test="${p.rank == 2}"><span class="medal">🥈</span></c:when>
            <c:when test="${p.rank == 3}"><span class="medal">🥉</span></c:when>
           <c:otherwise>${p.rank}</c:otherwise>
          </c:choose>
        </div>

         <div class="mp-rk-info">
					          <div class="mp-rk-name">${p.nickName}</div>
					          <div class="mp-rk-club">${p.clubName}</div>
					        </div>
					
					        <div class="mp-rk-score">${p.mom_score}</div>
					      </a>
    </c:forEach>
  </c:if>
					  
</c:if>
				 <%-- 팀 랭킹 리스트 --%>
				<c:if test="${MainOption eq 'team'}">
  				<%-- 골 랭킹 --%>
					  <c:if test="${pOption eq 'goal'}">
					    <c:forEach var="p" items="${rankingGoal}">
					      <a class="mp-rk-item"
					         href="${ctx}/user/profile.do?nickname=${p.nickName}">
					
					        <div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
					          <c:choose>
					           <c:when test="${p.rank == 1}"><span class="medal">🥇</span></c:when>
					           <c:when test="${p.rank == 2}"><span class="medal">🥈</span></c:when>
					           <c:when test="${p.rank == 3}"><span class="medal">🥉</span></c:when>
					            <c:otherwise>${p.rank}</c:otherwise>
					          </c:choose>
					        </div>
					
					        <div class="mp-rk-info">
					          <div class="mp-rk-name">${p.clubName}</div>
					          <div class="mp-rk-club">${p.region}</div>
					        </div>
					
					        <div class="mp-rk-score">${p.totalGoal}</div>
					      </a>
					    </c:forEach>
					  </c:if>
					
					
					  <%-- 어시 랭킹 --%>
					  <c:if test="${pOption eq 'assist'}">
					    <c:forEach var="p" items="${rankingAssist}">
					      <a class="mp-rk-item"
					         href="${ctx}/user/profile.do?nickname=${p.nickName}">
					
					        <div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
					          <c:choose>
					            <c:when test="${p.rank == 1}"><span class="medal">🥇</span></c:when>
					            <c:when test="${p.rank == 2}"><span class="medal">🥈</span></c:when>
					            <c:when test="${p.rank == 3}"><span class="medal">🥉</span></c:when>
					            <c:otherwise>${p.rank}</c:otherwise>
					          </c:choose>
					        </div>
					
					       <div class="mp-rk-info">
					          <div class="mp-rk-name">${p.clubName}</div>
					          <div class="mp-rk-club">${p.region}</div>
					        </div>
					
					        <div class="mp-rk-score">${p.assist_score}</div>
					      </a>
					    </c:forEach>
					  </c:if>
					  				<%-- MOM 랭킹 --%>
  <c:if test="${pOption eq 'mom'}">
    <c:forEach var="p" items="${rankingMom}">
      <a class="mp-rk-item"
         href="${ctx}/user/profile.do?nickname=${p.nickName}">

        <div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
          <c:choose>
            <c:when test="${p.rank == 1}"><span class="medal">🥇</span></c:when>
            <c:when test="${p.rank == 2}"><span class="medal">🥈</span></c:when>
            <c:when test="${p.rank == 3}"><span class="medal">🥉</span></c:when>
           <c:otherwise>${p.rank}</c:otherwise>
          </c:choose>
        </div>

        <div class="mp-rk-info">
					          <div class="mp-rk-name">${p.clubName}</div>
					          <div class="mp-rk-club">${p.region}</div>
					        </div>
					
					        <div class="mp-rk-score">${p.mom_score}</div>
					      </a>
    </c:forEach>
  </c:if>
				</c:if>
				

				

  

</div>

      <a class="mp-rk-more" href="${ctx}/rank/list.do">
        전체 랭킹 보기 →
      </a>
    </div>


    <%-- ─ 우측: 경기 일정 ─ --%>
    <div class="mp-panel mp-schedule">
      <div class="mp-panel-head">
        <div class="mp-panel-title">경기 일정</div>
      </div>

      <%-- 날짜 탭 --%>
      <div class="mp-sc-date-tabs">
  <c:forEach var="d" items="${dateTabs}">
    <button
      type="button"
      class="mp-sc-dtab ${d eq activeDate ? 'on' : ''}"
      onclick="setDate('${d}')">

      <c:out value="${d}"/>
    </button>
  </c:forEach>
</div>

      <%-- 시간대별 매치 --%>
      <c:choose>
        <c:when test="${empty scheduleByTime}">
          <div class="mp-empty">
            <div class="mp-empty-icon">⚽</div>
            <div class="mp-empty-msg">예정된 경기가 없습니다</div>
          </div>
        </c:when>
        <c:otherwise>
          <div class="mp-sc-list">
            <c:forEach var="entry" items="${scheduleByTime}">
              <div class="mp-sc-time-group">
                <div class="mp-sc-time"><c:out value="${entry.key}"/></div>
                <div class="mp-sc-matches">
                  <c:forEach var="m" items="${entry.value}">
                    <a class="mp-sc-match" href="${ctx}/match/detail.do?matchNum=${m.match_num}">
                		<span class="mp-sc-level">LV.<c:out value="${m.tier}"/></span>
                      <div class="mp-sc-team home">
						  <span class="mp-sc-logo">
						    <c:choose>
						      <c:when test="${not empty m.home_photo}">
						        <c:set var="mainHomePhoto" value="${m.home_photo}" />
						
						        <c:choose>
						          <%-- 외부 URL --%>
						          <c:when test="${fn:startsWith(mainHomePhoto, 'http://') or fn:startsWith(mainHomePhoto, 'https://')}">
						            <img src="${mainHomePhoto}" alt="홈팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='H';">
						          </c:when>
						
						          <%-- /upload/a.png, /uploads/club/a.png --%>
						          <c:when test="${fn:startsWith(mainHomePhoto, '/')}">
						            <img src="${ctx}${mainHomePhoto}" alt="홈팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='H';">
						          </c:when>
						
						          <%-- upload/a.png, uploads/club/a.png --%>
						          <c:when test="${fn:startsWith(mainHomePhoto, 'upload/') or fn:startsWith(mainHomePhoto, 'uploads/')}">
						            <img src="${ctx}/${mainHomePhoto}" alt="홈팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='H';">
						          </c:when>
						
						          <%-- 파일명만 있는 경우 --%>
						          <c:otherwise>
						            <img src="${ctx}/upload/${mainHomePhoto}" alt="홈팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='H';">
						          </c:otherwise>
						        </c:choose>
						      </c:when>
						
						      <c:otherwise>H</c:otherwise>
						    </c:choose>
						  </span>
						
						  <span class="mp-sc-tn"><c:out value="${m.home_name}"/></span>
						</div>
                      <div class="mp-sc-vs">vs</div>
                      <div class="mp-sc-team away">
						  <span class="mp-sc-logo">
						    <c:choose>
						      <c:when test="${not empty m.away_photo}">
						        <c:set var="mainAwayPhoto" value="${m.away_photo}" />
						
						        <c:choose>
						          <%-- 외부 URL --%>
						          <c:when test="${fn:startsWith(mainAwayPhoto, 'http://') or fn:startsWith(mainAwayPhoto, 'https://')}">
						            <img src="${mainAwayPhoto}" alt="어웨이팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='A';">
						          </c:when>
						
						          <%-- /upload/a.png, /uploads/club/a.png --%>
						          <c:when test="${fn:startsWith(mainAwayPhoto, '/')}">
						            <img src="${ctx}${mainAwayPhoto}" alt="어웨이팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='A';">
						          </c:when>
						
						          <%-- upload/a.png, uploads/club/a.png --%>
						          <c:when test="${fn:startsWith(mainAwayPhoto, 'upload/') or fn:startsWith(mainAwayPhoto, 'uploads/')}">
						            <img src="${ctx}/${mainAwayPhoto}" alt="어웨이팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='A';">
						          </c:when>
						
						          <%-- 파일명만 있는 경우 --%>
						          <c:otherwise>
						            <img src="${ctx}/upload/${mainAwayPhoto}" alt="어웨이팀 로고"
						                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
						                 onerror="this.remove();this.parentElement.textContent='A';">
						          </c:otherwise>
						        </c:choose>
						      </c:when>
						
						      <c:otherwise>A</c:otherwise>
						    </c:choose>
						  </span>
						
						  <span class="mp-sc-tn"><c:out value="${m.away_name}"/></span>
						</div>
                     <div class="mp-sc-score">
  						${m.home_score}:${m.away_score}
					 </div>
                      <div class="mp-sc-status ${m.status}">
                        <c:choose>
                          <c:when test="${m.status == 3}">종료</c:when>
                          <c:when test="${m.status == 2}">진행중</c:when>
                          <c:when test="${m.status == 1}">예정</c:when>
                        </c:choose>
                      </div>
                    </a>
                  </c:forEach>
                </div>
              </div>
            </c:forEach>
          </div>
        </c:otherwise>
      </c:choose>

      <a class="mp-sc-more" href="${ctx}/match/list.do">
        전체 경기 보기 →
      </a>
    </div>

  </section>

</div>
<script>
function setOption(option){

	 saveScroll();
    const params = new URLSearchParams(location.search);

    params.set('option', option);

    location.href =
        '${ctx}/main/main.do?' + params.toString();
}
</script>
<script>
function setOption2(moption){

	 saveScroll();
    const params = new URLSearchParams(location.search);

    params.set('moption', moption);

    location.href =
        '${ctx}/main/main.do?' + params.toString();
}
</script>
<script>
function setDate(date){

	 saveScroll();
    const params = new URLSearchParams(location.search);

    params.set('date', date);

    location.href =
        '${ctx}/main/main.do?' + params.toString();
}
</script>
<script>
/* =========================
   스크롤 위치 저장
========================= */
function saveScroll(){
    sessionStorage.setItem(
        'mainScrollY',
        window.scrollY
    );
}

/* =========================
   페이지 로드 시 복원
========================= */
window.addEventListener('load', function(){

    const scrollY =
        sessionStorage.getItem('mainScrollY');

    if(scrollY !== null){

        window.scrollTo({
            top: parseInt(scrollY),
            behavior: 'auto'
        });

        // 한번 복원 후 제거
        sessionStorage.removeItem('mainScrollY');
    }
});
</script>

<script>
/* ── 지난 매치 캐러셀 ── */
(function () {
  var track     = document.getElementById('carouselTrack');
  var indicator = document.getElementById('carouselIndicator');
  var prevBtn   = document.getElementById('carouselPrev');
  var nextBtn   = document.getElementById('carouselNext');
  if (!track) return;

  var slides  = track.querySelectorAll('.mp-carousel-slide');
  var total   = slides.length;
  var current = 0;
  var autoTimer;

  function goTo(idx) {
    current = (idx + total) % total;
    track.style.transform = 'translateX(-' + (current * 100) + '%)';
    indicator.textContent = (current + 1) + ' / ' + total;
  }

  function startAuto() {
    autoTimer = setInterval(function () { goTo(current + 1); }, 4000);
  }
  function stopAuto() { clearInterval(autoTimer); }

  prevBtn.addEventListener('click', function () { stopAuto(); goTo(current - 1); startAuto(); });
  nextBtn.addEventListener('click', function () { stopAuto(); goTo(current + 1); startAuto(); });

  // 터치 스와이프
  var startX = 0;
  track.addEventListener('touchstart', function (e) { startX = e.touches[0].clientX; }, { passive: true });
  track.addEventListener('touchend', function (e) {
    var diff = startX - e.changedTouches[0].clientX;
    if (Math.abs(diff) > 40) { stopAuto(); goTo(current + (diff > 0 ? 1 : -1)); startAuto(); }
  }, { passive: true });

  goTo(0);
  startAuto();
})();

</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>