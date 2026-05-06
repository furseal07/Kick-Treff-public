<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<script>
	window.onload = function(){
		const areaData = {
				"서울특별시": ["강남구","마포구","양천구"],
				"경기도": ["수원시","안양시","성남시"]
		};
		
		const sido = document.querySelector('#sido');
		const gungu = document.querySelector('#gungu');
		
		sido.addEventListener('change',function(){
			const selectedSido = this.value;
					
			 // 기존 option 제거
	        gungu.innerHTML =
	            '<option value="">시/군/구 전체</option>';

	        // 선택 안했으면 종료
	        if(!selectedSido) return;

	        // 지역 데이터 가져오기
	        const areas = areaData[selectedSido];

	        // option 추가
	        areas.forEach(function(area){

	            const option = document.createElement('option');

	            option.value = area;
	            option.textContent = area;

	            gungu.appendChild(option);
	            
	        });
		});
		
	};
</script>

<c:set var="pageTitle" value="매치 찾기" />
<c:set var="activeNav" value="match" />
<c:set var="pageCss"   value="match-list.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="ml-page">

  <%-- ══ LEFT: 필터 패널 ══ --%>
  <aside class="ml-sidebar">
  <form id="filterForm" method="get" action="${ctx}/com/match/list.do">
	<input type="hidden" id="sType" name="sType" value="${param.sType}">
    <input type="hidden" id="status" name="status" value="${param.status}">
    <input type="hidden" id="resDate" name="resDate" value="${param.resDate}">
    <input type="hidden" id="tier" name="tier" value="${param.tier}">
    
    
    <%-- 종목 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">종목 <span class="ml-dot">●</span></div>
      <div class="ml-sport-toggle">
        <button type="button" class="ml-sp-btn btn-filter ${empty param.sType ? 'on' : ''}" data-target="sType" data-val="">전체</button>
  		<button type="button" class="ml-sp-btn btn-filter ${param.sType == '1' ? 'on' : ''}" data-target="sType" data-val="1">⚽ 축구</button>
  		<button type="button" class="ml-sp-btn btn-filter ${param.sType == '2' ? 'on' : ''}" data-target="sType" data-val="2">🥅 풋살</button>
      </div>
    </div>

    <%-- 매치 상태 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">매치 상태</div>
      <div class="ml-status-list">
        <button type="button" class="ml-st-btn btn-filter ${empty param.status ? 'on' : '' }" data-target="status" data-val="1">
          <span class="ml-st-dot blue"></span>
          <span class="ml-st-label">모집중</span>
          <span class="ml-st-cnt">${statusCounts.recruiting}</span>
        </button>
        <button type="button" class="ml-st-btn btn-filter ${empty param.status == '1' ? 'on' : '' }" data-target="status" data-val="2">
          <span class="ml-st-dot green"></span>
          <span class="ml-st-label">확정됨</span>
          <span class="ml-st-cnt">${statusCounts.confirmed}</span>
        </button>
        <button type="button" class="ml-st-btn btn-filter ${empty param.status == '2' ? 'on' : '' }" data-target="status" data-val="3">
          <span class="ml-st-dot gray"></span>
          <span class="ml-st-label">종료</span>
          <span class="ml-st-cnt">${statusCounts.done}</span>
        </button>
      </div>
    </div>

    <%-- 지역 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">지역</div>
      <select class="ml-f-sel" id="sido" name="sido">
        <option value="" selected>시/도 전체</option>
        <option value="서울특별시">서울특별시</option>
        <option value="경기도">경기도</option>
      </select>
      <select class="ml-f-sel" id="gungu" name="gungu">
        <option value="">시/군/구 전체</option>
      </select>
    </div>
	
    <%-- 날짜 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">날짜</div>
      <div class="ml-date-pills">
      	<button type="button" class="ml-dp ${empty param.resDate ? 'on' : '' }" data-value="">전체</button>
        <button type="button" class="ml-dp ${ param.resDate == '1' ? 'on' : '' }" data-value="1">오늘</button>
        <button type="button" class="ml-dp ${ param.resDate == '2' ? 'on' : '' }" data-value="2">이번 주</button>
        <button type="button" class="ml-dp ${ param.resDate == '3' ? 'on' : '' }" data-value="3">이번 달</button>
      </div>
    </div>

    <%-- 티어 제한 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">티어 제한</div>
      <div class="ml-tier-chips">
        <button type="button" class="ml-tc btn-filter ${empty param.tier ? 'on' : ''}" data-target="tier" data-val="">제한 없음</button>
  		<button type="button" class="ml-tc bronze btn-filter ${param.tier == '1' ? 'on' : ''}" data-target="tier" data-val="1">Bronze</button>
  		<button type="button" class="ml-tc silver btn-filter ${param.tier == '2' ? 'on' : ''}" data-target="tier" data-val="2">Silver</button>
        <button type="button" class="ml-tc silver btn-filter ${param.tier == '3' ? 'on' : ''}" data-target="tier" data-val="3">Gold</button>
        <button type="button" class="ml-tc silver btn-filter ${param.tier == '4' ? 'on' : ''}" data-target="tier" data-val="4">Platinum</button>
        <button type="button" class="ml-tc silver btn-filter ${param.tier == '5' ? 'on' : ''}" data-target="tier" data-val="5">Diamond</button>
      </div>
    </div>

    <button class="ml-reset-btn">
      <span>↺</span> 필터 초기화
    </button>
    </form>
  </aside>

  <%-- ══ RIGHT: MAIN ══ --%>
  <main class="ml-main">

    <%-- 상단 바 --%>
    <div class="ml-top-bar">
      <div class="ml-top-left">
        <h1 class="ml-page-title">매치 찾기</h1>
        <div class="ml-result-cnt">
          <span class="n">${totalCount}</span>건의 매치
        </div>
      </div>
      <div class="ml-top-right">
        <select class="ml-sort-sel">
          <option>경기 일자 가까운 순</option>
          <option>최신 등록순</option>
          <option>모집 마감 임박순</option>
        </select>
        <a class="ml-btn-create" href="${ctx}/usr/match/createForm.do">+ 매치 개설</a>
      </div>
    </div>

    <%-- 검색바 --%>
    <form class="ml-search-bar" method="get" action="${ctx}/com/match/list.do">
      <input class="ml-search-input" type="text" name="keyword"
             placeholder="팀명, 구장명으로 검색하세요"
             value="${param.keyword}">
      <div class="ml-search-divider"></div>
      <button class="ml-search-btn" type="submit">🔍 &nbsp;검색</button>
    </form>

    <%-- 적용된 필터 --%>
    <div class="ml-af-row">
      <span class="ml-af-lbl">적용된 필터</span>
      <button class="ml-af-tag">서울특별시 <span class="ml-af-rm">✕</span></button>
      <button class="ml-af-tag">모집중 <span class="ml-af-rm">✕</span></button>
      <button class="ml-af-tag">Bronze <span class="ml-af-rm">✕</span></button>
      <button class="ml-af-tag">Silver <span class="ml-af-rm">✕</span></button>
      <button class="ml-af-tag">오늘 <span class="ml-af-rm">✕</span></button>
    </div>

    <%-- ══ FEATURED 매치 ══ --%>
    <c:if test="${not empty featured}">
      <div class="ml-feat-card">
        <div class="ml-fl">
          <div class="ml-f-ey">이번 주 주목 매치</div>
          <div class="ml-f-teams">
            <div class="ml-f-team">
              <div class="ml-f-logo"><c:out value="${featured.homeClubLogo}"/></div>
              <div class="ml-f-tn"><c:out value="${featured.homeClubName}"/></div>
            </div>
            <div class="ml-f-vs">VS</div>
            <div class="ml-f-team">
              <div class="ml-f-logo ${empty featured.awayClubName ? 'empty' : ''}">
                <c:out value="${featured.awayClubLogo}"/>
              </div>
              <div class="ml-f-tn ${empty featured.awayClubName ? 'empty' : ''}">
                <c:choose>
                  <c:when test="${empty featured.awayClubName}">상대팀<br>모집중</c:when>
                  <c:otherwise><c:out value="${featured.awayClubName}"/></c:otherwise>
                </c:choose>
              </div>
            </div>
          </div>
          <div class="ml-f-meta">
            <div class="ml-f-mi">📅 <span class="v"><c:out value="${featured.dateLabel}"/></span></div>
            <div class="ml-f-mi">📍 <span class="v"><c:out value="${featured.venueLabel}"/></span></div>
            <div class="ml-f-mi">⚽ <span class="v"><c:out value="${featured.playFormat}"/></span></div>
            <div class="ml-f-mi">티어 <span class="v tier-${featured.tierClass}">
              <c:out value="${featured.tierLabel}"/>
            </span></div>
          </div>
        </div>
        <div class="ml-fr">
          <div class="ml-f-stats">
            <div class="ml-f-stat">
              <div class="ml-f-sv lime">${featured.confirmedCount}</div>
              <div class="ml-f-sl">참여 확정</div>
            </div>
            <div class="ml-f-stat">
              <div class="ml-f-sv">${featured.teamSize}</div>
              <div class="ml-f-sl">팀당 인원</div>
            </div>
            <div class="ml-f-stat">
              <div class="ml-f-sv amber">${featured.availableCount}</div>
              <div class="ml-f-sl">남은 자리</div>
            </div>
          </div>
          <div class="ml-f-btns">
            <a class="ml-btn-apply"
               href="${ctx}/usr/match/apply.do?matchNum=${featured.matchNum}">
              ▶ 매치 신청하기
            </a>
            <a class="ml-btn-detail"
               href="${ctx}/com/match/detail.do?matchNum=${featured.matchNum}">
              상세 보기
            </a>
          </div>
        </div>
      </div>
    </c:if>

    <%-- ══ MATCH GRID ══ --%>
    <c:choose>
      <c:when test="${empty matches}">
        <div class="ml-empty">
          <div class="ml-empty-icon">⚽</div>
          <div class="ml-empty-msg">조건에 맞는 매치가 없습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="ml-mgrid">
          <c:forEach var="m" items="${matches}">
            <div class="ml-mc ${m.status}">
              <%-- 카드 헤더 --%>
              <div class="ml-mc-h">
                <span class="ml-mc-sport"><c:out value="${m.sport}"/></span>
                <span class="ml-mc-bdg b-${m.status}">
                  <span class="ml-mc-dot"></span>
                  <c:choose>
                    <c:when test="${m.status eq 'recruiting'}">모집중</c:when>
                    <c:when test="${m.status eq 'confirmed'}">확정</c:when>
                    <c:when test="${m.status eq 'done'}">종료</c:when>
                    <c:when test="${m.status eq 'cancelled'}">취소</c:when>
                  </c:choose>
                </span>
              </div>

              <%-- 카드 본문 --%>
              <div class="ml-mc-b">
                <%-- 티어 또는 결과 --%>
                <div class="ml-mc-tier-row">
                  <c:choose>
                    <c:when test="${not empty m.scoreLabel}">
                      <span class="ml-mc-score">${m.scoreLabel}</span>
                    </c:when>
                    <c:otherwise>
                      <span class="ml-mc-tier tier-${m.tierClass}">
                        <c:out value="${m.tierLabel}"/>
                      </span>
                    </c:otherwise>
                  </c:choose>
                </div>

                <%-- 팀 vs 팀 --%>
                <div class="ml-mc-teams">
                  <div class="ml-mc-team">
                    <div class="ml-mc-logo"><c:out value="${m.homeClubLogo}"/></div>
                    <div class="ml-mc-tn"><c:out value="${m.homeClubName}"/></div>
                  </div>
                  <div class="ml-mc-vs">VS</div>
                  <div class="ml-mc-team">
                    <div class="ml-mc-logo ${empty m.awayClubName ? 'empty' : ''}">
                      <c:out value="${m.awayClubLogo}"/>
                    </div>
                    <div class="ml-mc-tn ${empty m.awayClubName ? 'empty' : ''}">
                      <c:choose>
                        <c:when test="${empty m.awayClubName}">모집중</c:when>
                        <c:otherwise><c:out value="${m.awayClubName}"/></c:otherwise>
                      </c:choose>
                    </div>
                  </div>
                </div>

                <%-- 메타 --%>
                <div class="ml-mc-meta">
                  <div class="ml-mc-mr">
                    <span class="ml-mc-icon">📅</span>
                    <span class="ml-mc-mt"><span class="hi"><c:out value="${m.dateLabel}"/></span></span>
                  </div>
                  <div class="ml-mc-mr">
                    <span class="ml-mc-icon">📍</span>
                    <span class="ml-mc-mt"><c:out value="${m.venueLabel}"/></span>
                  </div>
                  <c:if test="${not empty m.extraLabel}">
                    <div class="ml-mc-mr">
                      <span class="ml-mc-mt extra"><c:out value="${m.extraLabel}"/></span>
                    </div>
                  </c:if>
                </div>
              </div>

              <%-- 카드 푸터 --%>
              <div class="ml-mc-f">
                <c:choose>
                  <c:when test="${m.status eq 'recruiting'}">
                    <span class="ml-mc-slots">
                      <span class="avail">${m.slotLabel}</span> 참여 확정
                    </span>
                    <a class="ml-mc-cta pri"
                       href="${ctx}/usr/match/apply.do?matchNum=${m.matchNum}">
                      신청하기
                    </a>
                  </c:when>
                  <c:when test="${m.status eq 'confirmed'}">
                    <span class="ml-mc-slots">
                      <span class="avail">${m.slotLabel}</span> 인원 확정
                    </span>
                    <a class="ml-mc-cta sec"
                       href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
                      상세 보기
                    </a>
                  </c:when>
                  <c:when test="${m.status eq 'done'}">
                    <span class="ml-mc-slots">경기 결과 등록 완료</span>
                    <a class="ml-mc-cta sec"
                       href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
                      결과 보기
                    </a>
                  </c:when>
                  <c:when test="${m.status eq 'cancelled'}">
                    <span class="ml-mc-slots cancelled-msg">매치가 취소되었습니다</span>
                    <a class="ml-mc-cta dis"
                       href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
                      상세
                    </a>
                  </c:when>
                </c:choose>
              </div>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

    <%-- 페이징 --%>
    <div class="ml-pagination">
      ${page }
    </div>

  </main>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
