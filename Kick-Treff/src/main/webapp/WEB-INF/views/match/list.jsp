<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<script>
window.onload = function () {

    // ── 필터 버튼 클릭 ───────────────────────────
    document.querySelectorAll('.btn-filter').forEach(function (btn) {
        btn.addEventListener('click', function () {
            const target = this.dataset.target;
            const val    = this.dataset.val;

            // hidden input에 값 세팅
            document.getElementById(target).value = val;

            // 같은 그룹 버튼 on 클래스 토글
            const siblings = document.querySelectorAll(
                '[data-target="' + target + '"]'
            );
            siblings.forEach(b => b.classList.remove('on'));
            this.classList.add('on');

            // 폼 제출
            document.getElementById('filterForm').submit();
        });
    });

    // ── 시도/구군 연동 ────────────────────────────
    const areaData = {
        "서울특별시": ["강남구", "마포구", "양천구"],
        "경기도":     ["수원시", "안양시", "성남시"]
    };

    const sido  = document.querySelector('#sido');
    const gungu = document.querySelector('#gungu');

    function fillGungu(sidoVal, selectGungu) {
        gungu.innerHTML = '<option value="">시/군/구 전체</option>';
        if (!sidoVal || !areaData[sidoVal]) return;

        areaData[sidoVal].forEach(function (area) {
            const opt = document.createElement('option');
            opt.value       = area;
            opt.textContent = area;
            if (area === selectGungu) opt.selected = true;
            gungu.appendChild(opt);
        });
    }
    
    const savedSido  = document.getElementById('sido_val').value;
    const savedGungu = document.getElementById('gungu_val').value;
    
    if (savedSido) {
        sido.value = savedSido;
        fillGungu(savedSido, savedGungu);
    }
    
    sido.addEventListener('change', function () {
        const selectedSido = this.value;

        fillGungu(selectedSido, '');

        // region = 시도값 (구군 미선택 상태)
        document.getElementById('region').value = selectedSido;
        document.getElementById('filterForm').submit();
    });
    
    
    gungu.addEventListener('change', function () {
        const selectedGungu = this.value;

        // 구군 선택했으면 구군값, 아니면 시도값
        document.getElementById('region').value =
            selectedGungu ? selectedGungu : sido.value;

        document.getElementById('filterForm').submit();
    });

        

    // ── 필터 초기화 ───────────────────────────────
    document.querySelector('.ml-reset-btn').addEventListener('click', function () {
        ['sType', 'status', 'region', 'resDate', 'tier'].forEach(function (id) {
            document.getElementById(id).value = '';
        });
        sido.value = '';
        gungu.innerHTML = '<option value="">시/군/구 전체</option>';
        document.getElementById('filterForm').submit();
    });
};

function clearFilter(targetId) {
    // sido 클릭 시 region, gungu도 같이 초기화
    if (targetId === 'sido') {
        document.getElementById('region').value = '';
        document.getElementById('sido').value   = '';
        document.getElementById('gungu').innerHTML =
            '<option value="">시/군/구 전체</option>';
        document.getElementById('filterForm').submit();
        return;
    }

    // gungu 클릭 시 region을 시도값으로 되돌림
    if (targetId === 'gungu') {
        const sidoVal = document.getElementById('sido').value;
        document.getElementById('region').value = sidoVal;
        document.getElementById('gungu').value  = '';
        document.getElementById('filterForm').submit();
        return;
    }

    // 나머지 필터
    const input = document.getElementById(targetId);
    if (input) input.value = '';
    document.getElementById('filterForm').submit();
}
</script>

<c:set var="pageTitle" value="매치 찾기" />
<c:set var="activeNav" value="match" />
<c:set var="pageCss"   value="match-list.css" />
<c:set var="pagingCss" value="paging-util.css"/>

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="ml-page">

  <%-- ══ LEFT: 필터 패널 ══ --%>
  <aside class="ml-sidebar">
  <form id="filterForm" method="get" action="${ctx}/com/match/list.do">
	<input type="hidden" id="sType" name="sType" value="${param.sType}">
    <input type="hidden" id="status" name="status" value="${param.status}">
    <input type="hidden" id="region" name="region" value="${param.region}">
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
     	 <button type="button" class="ml-st-btn btn-filter ${empty param.status ? 'on' : '' }" data-target="status" data-val="">
          <span class="ml-st-dot lime"></span>
          <span class="ml-st-label">전체</span>
        </button>
        <button type="button" class="ml-st-btn btn-filter ${param.status == '1' ? 'on' : '' }" data-target="status" data-val="1">
          <span class="ml-st-dot blue"></span>
          <span class="ml-st-label">모집중</span>
        </button>
        <button type="button" class="ml-st-btn btn-filter ${param.status == '2' ? 'on' : '' }" data-target="status" data-val="2">
          <span class="ml-st-dot green"></span>
          <span class="ml-st-label">확정됨</span>
        </button>
        <button type="button" class="ml-st-btn btn-filter ${param.status == '3' ? 'on' : '' }" data-target="status" data-val="3">
          <span class="ml-st-dot gray"></span>
          <span class="ml-st-label">경기종료</span>
        </button>
      </div>
    </div>

    <%-- 지역 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">지역</div>
      <select class="ml-f-sel" id="sido" name="sido">
        <option value="">시/도 전체</option>
        <option value="서울특별시" ${param.sido == '서울특별시' ? 'selected' : '' }>서울특별시</option>
        <option value="경기도" ${param.sido == '경기도' ? 'selected' : '' }>경기도</option>
      </select>
      <select class="ml-f-sel" id="gungu" name="gungu">
        <option value="">시/군/구 전체</option>
      </select>
      <input type="hidden" id="sido_val"  value="${param.sido}">
  	  <input type="hidden" id="gungu_val" value="${param.gungu}">
    </div>
	
    <%-- 날짜 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">날짜</div>
      <div class="ml-date-pills">
      	<button type="button" class="ml-dp btn-filter ${empty param.resDate ? 'on' : '' }" data-target="resDate" data-val="">전체</button>
        <button type="button" class="ml-dp btn-filter ${ param.resDate == '1' ? 'on' : '' }" data-target="resDate" data-val="1">오늘</button>
        <button type="button" class="ml-dp btn-filter ${ param.resDate == '2' ? 'on' : '' }" data-target="resDate" data-val="2">이번 주</button>
        <button type="button" class="ml-dp btn-filter ${ param.resDate == '3' ? 'on' : '' }" data-target="resDate" data-val="3">이번 달</button>
      </div>
    </div>

    <%-- 티어 제한 --%>
    <div class="ml-fg">
      <div class="ml-fg-label">티어 제한</div>
      <div class="ml-tier-chips">
        <button type="button" class="ml-tc btn-filter ${empty param.tier ? 'on' : ''}" data-target="tier" data-val="">제한 없음</button>
  		<button type="button" class="ml-tc bronze btn-filter ${param.tier == '1' ? 'on' : ''}" data-target="tier" data-val="1">Bronze</button>
  		<button type="button" class="ml-tc silver btn-filter ${param.tier == '2' ? 'on' : ''}" data-target="tier" data-val="2">Silver</button>
		<button type="button" class="ml-tc gold btn-filter ${param.tier == '3' ? 'on' : ''}" data-target="tier" data-val="3">Gold</button>
		<button type="button" class="ml-tc platinum btn-filter ${param.tier == '4' ? 'on' : ''}" data-target="tier" data-val="4">Platinum</button>
		<button type="button" class="ml-tc diamond btn-filter ${param.tier == '5' ? 'on' : ''}" data-target="tier" data-val="5">Diamond</button>
      </div>
    </div>

	<button type="button" class="ml-reset-btn">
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
		
		  <span class="ml-result-cnt">
		    총 <span class="n">${empty count ? 0 : count}</span>개의 경기
		  </span>
		</div>
      <div class="ml-top-right">
        <a class="ml-btn-create" href="${ctx}/com/match/matchCreateForm.do">+ 매치 개설</a>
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

  <%-- 종목 --%>
  <c:if test="${not empty param.sType}">
    <button type="button" class="ml-af-tag"
            onclick="clearFilter('sType')">
      <c:choose>
        <c:when test="${param.sType == '1'}">⚽ 축구</c:when>
        <c:when test="${param.sType == '2'}">🥅 풋살</c:when>
      </c:choose>
      <span class="ml-af-rm">✕</span>
    </button>
  </c:if>

  <%-- 매치 상태 --%>
  <c:if test="${not empty param.status}">
    <button type="button" class="ml-af-tag"
            onclick="clearFilter('status')">
      <c:choose>
        <c:when test="${param.status == '1'}">모집중</c:when>
        <c:when test="${param.status == '2'}">확정됨</c:when>
        <c:when test="${param.status == '3'}">경기완료</c:when>
        <c:when test="${param.status == '4'}">취소됨</c:when>
      </c:choose>
      <span class="ml-af-rm">✕</span>
    </button>
  </c:if>

  <%-- 지역 (시도) --%>
  <c:if test="${not empty param.sido}">
    <button type="button" class="ml-af-tag"
            onclick="clearFilter('sido')">
      ${param.sido}
      <span class="ml-af-rm">✕</span>
    </button>
  </c:if>

  <%-- 지역 (구군) --%>
  <c:if test="${not empty param.gungu}">
    <button type="button" class="ml-af-tag"
            onclick="clearFilter('gungu')">
      ${param.gungu}
      <span class="ml-af-rm">✕</span>
    </button>
  </c:if>

  <%-- 날짜 --%>
  <c:if test="${not empty param.resDate}">
    <button type="button" class="ml-af-tag"
            onclick="clearFilter('resDate')">
      <c:choose>
        <c:when test="${param.resDate == '1'}">오늘</c:when>
        <c:when test="${param.resDate == '2'}">이번 주</c:when>
        <c:when test="${param.resDate == '3'}">이번 달</c:when>
      </c:choose>
      <span class="ml-af-rm">✕</span>
    </button>
  </c:if>

  <%-- 티어 --%>
  <c:if test="${not empty param.tier}">
    <button type="button" class="ml-af-tag"
            onclick="clearFilter('tier')">
      <c:choose>
        <c:when test="${param.tier == '1'}">Bronze</c:when>
        <c:when test="${param.tier == '2'}">Silver</c:when>
        <c:when test="${param.tier == '3'}">Gold</c:when>
        <c:when test="${param.tier == '4'}">Platinum</c:when>
        <c:when test="${param.tier == '5'}">Diamond</c:when>
      </c:choose>
      <span class="ml-af-rm">✕</span>
    </button>
  </c:if>

  <%-- 아무것도 없으면 안내문구 --%>
  <c:if test="${empty param.sType && empty param.status
               && empty param.sido && empty param.gungu
               && empty param.resDate && empty param.tier}">
    <span style="font-size:11px; color:#ccc;">없음</span>
  </c:if>

</div>

  	<div id="matchListArea">
    <%-- ══ MATCH GRID ══ --%>
    <c:choose>
      <c:when test="${empty list}">
        <div class="ml-empty">
          <div class="ml-empty-icon">⚽</div>
          <div class="ml-empty-msg">조건에 맞는 매치가 없습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="ml-mgrid">
			<c:forEach var="m" items="${list}">
			
			  <%--
			    목록의 신청하기 노출 조건
			    - 로그인 상태
			    - 내 클럽이 있음
			    - 내가 팀장임
			    - 모집중 상태
			    - 아직 상대팀이 없음
			    - 내 클럽이 홈팀이 아님
			  --%>
			<c:set var="isLogin" value="${not empty sessionScope.user_num}" />
			<c:set var="myClubNum" value="${requestScope.myClubNum}" />
			<c:set var="isClubLeader" value="${requestScope.isClubLeader eq true}" />
			
			<%--
			  이미 내 팀이 이 매치에 신청한 상태인지 확인
			  1 = 신청중
			  2 = 승인됨
			  0 = 신청 없음
			--%>
			<c:set var="alreadyApplied"
			       value="${m.my_application_status == 1 or m.my_application_status == 2}" />
			
			<%--
			  신청하기 노출 조건
			  - 로그인 상태
			  - 내 클럽 있음
			  - 내가 팀장
			  - 모집중 경기
			  - 상대팀 아직 없음
			  - 내 팀이 홈팀이 아님
			  - 내 팀이 아직 이 경기에 신청하지 않음
			--%>
			<c:set var="canShowApply"
			       value="${isLogin
			                and myClubNum > 0
			                and isClubLeader
			                and m.status == 1
			                and empty m.away_name
			                and myClubNum ne m.home_num
			                and not alreadyApplied}" />
			
			  <div class="ml-mc">
			              <%-- 카드 헤더 --%>
              <div class="ml-mc-h">
                <span class="ml-mc-sport">
                  <c:choose>
                    <c:when test="${m.s_type == 1}">⚽ 축구</c:when>
                    <c:when test="${m.s_type == 2}">🥅 풋살</c:when>
                  </c:choose>
                </span>
                
                <%-- 매치 상태 (1:모집중, 2:모집마감, 3:종료, 4:취소) --%>
                <c:choose>
                  <c:when test="${m.status == 1}">
                    <span class="ml-mc-bdg b-recruiting"><span class="ml-mc-dot"></span>모집중</span>
                  </c:when>
                  <c:when test="${m.status == 2}">
                    <span class="ml-mc-bdg b-confirmed"><span class="ml-mc-dot"></span>확정</span>
                  </c:when>
                  <c:when test="${m.status == 3}">
                    <span class="ml-mc-bdg b-done"><span class="ml-mc-dot"></span>경기완료</span>
                  </c:when>
                  <c:when test="${m.status == 4}">
                    <span class="ml-mc-bdg b-done"><span class="ml-mc-dot"></span>취소경기</span>
                  </c:when>
                </c:choose>
              </div>

              <%-- 카드 본문 --%>
              <div class="ml-mc-b">
                <%-- 티어 --%>
                <div class="ml-mc-tier-row">
                  <c:choose>
                    <c:when test="${m.tier == 1}"><span class="ml-mc-tier tier-bronze">Bronze</span></c:when>
                    <c:when test="${m.tier == 2}"><span class="ml-mc-tier tier-silver">Silver</span></c:when>
                    <c:when test="${m.tier == 3}"><span class="ml-mc-tier tier-gold">Gold</span></c:when>
                    <c:when test="${m.tier == 4}"><span class="ml-mc-tier tier-platinum">Platinum</span></c:when>
                    <c:when test="${m.tier == 5}"><span class="ml-mc-tier tier-diamond">Diamond</span></c:when>
                  </c:choose>
                </div>

                <%-- 팀 vs 팀 --%>
                <div class="ml-mc-teams">
                  <div class="ml-mc-team">
                    <div class="ml-mc-logo">
					  <c:choose>
					    <c:when test="${not empty m.home_photo}">
					
					      <c:choose>
					        <%-- 외부 URL --%>
					        <c:when test="${fn:startsWith(m.home_photo, 'http://') or fn:startsWith(m.home_photo, 'https://')}">
					          <c:set var="homePhotoSrc" value="${m.home_photo}" />
					        </c:when>
					
					        <%-- /upload/a.png, /uploads/club/a.png --%>
					        <c:when test="${fn:startsWith(m.home_photo, '/')}">
					          <c:set var="homePhotoSrc" value="${ctx}${m.home_photo}" />
					        </c:when>
					
					        <%-- upload/a.png, uploads/club/a.png --%>
					        <c:when test="${fn:startsWith(m.home_photo, 'upload/') or fn:startsWith(m.home_photo, 'uploads/')}">
					          <c:set var="homePhotoSrc" value="${ctx}/${m.home_photo}" />
					        </c:when>
					
					        <%-- 파일명만 있는 경우 --%>
					        <c:otherwise>
					          <c:set var="homePhotoSrc" value="${ctx}/upload/${m.home_photo}" />
					        </c:otherwise>
					      </c:choose>
					
					      <img src="${homePhotoSrc}" alt="${m.home_name}"
					           style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
					           onerror="this.remove();this.parentElement.textContent='H';">
					
					    </c:when>
					    <c:otherwise>H</c:otherwise>
					  </c:choose>
					</div>
                    <div class="ml-mc-tn"><c:out value="${m.home_name}"/></div>
                  </div>
                  <div class="ml-mc-vs">VS</div>
                  <div class="ml-mc-team">
                    <div class="ml-mc-logo ${empty m.away_name ? 'empty' : ''}">
					  <c:choose>
					    <c:when test="${not empty m.away_photo}">
					
					      <c:choose>
					        <%-- 외부 URL --%>
					        <c:when test="${fn:startsWith(m.away_photo, 'http://') or fn:startsWith(m.away_photo, 'https://')}">
					          <c:set var="awayPhotoSrc" value="${m.away_photo}" />
					        </c:when>
					
					        <%-- /upload/a.png, /uploads/club/a.png --%>
					        <c:when test="${fn:startsWith(m.away_photo, '/')}">
					          <c:set var="awayPhotoSrc" value="${ctx}${m.away_photo}" />
					        </c:when>
					
					        <%-- upload/a.png, uploads/club/a.png --%>
					        <c:when test="${fn:startsWith(m.away_photo, 'upload/') or fn:startsWith(m.away_photo, 'uploads/')}">
					          <c:set var="awayPhotoSrc" value="${ctx}/${m.away_photo}" />
					        </c:when>
					
					        <%-- 파일명만 있는 경우 --%>
					        <c:otherwise>
					          <c:set var="awayPhotoSrc" value="${ctx}/upload/${m.away_photo}" />
					        </c:otherwise>
					      </c:choose>
					
					      <img src="${awayPhotoSrc}" alt="${m.away_name}"
					           style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
					           onerror="this.remove();this.parentElement.textContent='A';">
					
					    </c:when>
					    <c:otherwise>
					      <c:choose>
					        <c:when test="${empty m.away_name}">?</c:when>
					        <c:otherwise>A</c:otherwise>
					      </c:choose>
					    </c:otherwise>
					  </c:choose>
					</div>
                    <div class="ml-mc-tn ${empty m.away_name ? 'empty' : ''}">
                      <c:choose>
                        <c:when test="${empty m.away_name}">모집중</c:when>
                        <c:otherwise><c:out value="${m.away_name}"/></c:otherwise>
                      </c:choose>
                    </div>
                  </div>
                </div>

                <%-- 메타 (날짜, 구장) --%>
                <div class="ml-mc-meta">
                  <div class="ml-mc-mr">
                    <span class="ml-mc-icon">📅</span>
                    <span class="ml-mc-mt"><span class="hi">날짜 ${m.res_date} / 
                    시간 ${fn:substring(m.res_time,0,2)}:00 ~ ${fn:substring(m.res_time,2,4)}:00
                    </span></span>
                  </div>
                  <div class="ml-mc-mr">
                    <span class="ml-mc-icon">📍</span>
                    <span class="ml-mc-mt"><c:out value="${m.stadiumName}"/></span>
                  </div>
                </div>
              </div>

				<%-- 카드 푸터 (버튼 영역) --%>
				<div class="ml-mc-f">
				  <c:choose>
				
				    <%-- 모집중 --%>
				    <c:when test="${m.status == 1}">
				      <span class="ml-mc-slots">
				        팀 모집인원: <span class="avail">${m.pnum}</span>명
				      </span>
				
				      <div class="ml-mc-actions">
				
				        <%-- 신청하기: 로그인 + 클럽 소속 + 팀장 + 내 팀 매치 아님일 때만 노출 --%>
				        <c:if test="${canShowApply}">
				          <a class="ml-mc-cta pri"
				             href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				            신청하기
				          </a>
				        </c:if>
				
				        <%-- 상세보기: 비로그인은 alert 후 로그인 이동 --%>
				        <c:choose>
				          <c:when test="${isLogin}">
				            <a class="ml-mc-cta sec"
				               href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				              상세보기
				            </a>
				          </c:when>
				
				          <c:otherwise>
				            <a class="ml-mc-cta sec js-login-required"
				               href="${ctx}/users/loginUserForm.do"
				               data-message="로그인 후 경기 상세정보를 확인할 수 있습니다.">
				              상세보기
				            </a>
				          </c:otherwise>
				        </c:choose>
				
				      </div>
				    </c:when>
				
				    <%-- 확정됨 --%>
				    <c:when test="${m.status == 2}">
				      <span class="ml-mc-slots">
				        팀 모집인원: <span class="avail">${m.pnum}</span>명
				      </span>
				
				      <div class="ml-mc-actions">
				        <c:choose>
				          <c:when test="${isLogin}">
				            <a class="ml-mc-cta sec"
				               href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				              상세보기
				            </a>
				          </c:when>
				
				          <c:otherwise>
				            <a class="ml-mc-cta sec js-login-required"
				               href="${ctx}/users/loginUserForm.do"
				               data-message="로그인 후 경기 상세정보를 확인할 수 있습니다.">
				              상세보기
				            </a>
				          </c:otherwise>
				        </c:choose>
				      </div>
				    </c:when>
				
				    <%-- 경기완료 --%>
				    <c:when test="${m.status == 3}">
				      <span class="ml-mc-slots">경기 종료</span>
				
				      <div class="ml-mc-actions">
				        <c:choose>
				          <c:when test="${isLogin}">
				            <a class="ml-mc-cta sec"
				               href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				              결과 보기
				            </a>
				          </c:when>
				
				          <c:otherwise>
				            <a class="ml-mc-cta sec js-login-required"
				               href="${ctx}/users/loginUserForm.do"
				               data-message="로그인 후 경기 결과를 확인할 수 있습니다.">
				              결과 보기
				            </a>
				          </c:otherwise>
				        </c:choose>
				      </div>
				    </c:when>
				
				    <%-- 취소 --%>
				    <c:otherwise>
				      <span class="ml-mc-slots">경기 취소</span>
				
				      <div class="ml-mc-actions">
				        <c:choose>
				          <c:when test="${isLogin}">
				            <a class="ml-mc-cta sec"
				               href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				              상세보기
				            </a>
				          </c:when>
				
				          <c:otherwise>
				            <a class="ml-mc-cta sec js-login-required"
				               href="${ctx}/users/loginUserForm.do"
				               data-message="로그인 후 경기 상세정보를 확인할 수 있습니다.">
				              상세보기
				            </a>
				          </c:otherwise>
				        </c:choose>
				      </div>
				    </c:otherwise>
				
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
	</div>
  </main>
</div>
<script>
document.addEventListener('click', function(event) {
  const loginRequiredLink = event.target.closest('.js-login-required');

  if (!loginRequiredLink) {
    return;
  }

  event.preventDefault();

  const message = loginRequiredLink.dataset.message || '로그인 후 이용 가능합니다.';
  const loginUrl = loginRequiredLink.getAttribute('href');

  alert(message);
  location.href = loginUrl;
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>

