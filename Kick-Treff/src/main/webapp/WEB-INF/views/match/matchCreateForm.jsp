<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="매치 개설" />
<c:set var="activeNav" value="match" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="match-create" />
<c:set var="pageCss" value="match-create.css" />
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<script>

window.goToBooking = function(){
	const stadiumNum = document.getElementById('selectedStadiumNum').value;
	if (!stadiumNum) return;
	location.href = '${ctx}/com/match/matchReservation.do?stadium_num='+stadiumNum;
};

window.onload = function () {

    const areaData = {
        "서울특별시": ["강남구", "마포구", "양천구", "송파구", "강서구"],
        "경기도": ["수원시", "안양시", "성남시", "고양시", "부천시"],
    };

    const sido = document.querySelector('#sido');
    const gungu = document.querySelector('#gungu');
    const region = document.querySelector('#region');
    const filterForm = document.querySelector('#filterForm');

    function fillGungu(sidoVal, selectedGungu) {
        gungu.innerHTML = '<option value="">시/군/구 전체</option>';

        if (!sidoVal || !areaData[sidoVal]) {
            return;
        }

        areaData[sidoVal].forEach(function (area) {
            const option = document.createElement('option');
            option.value = area;
            option.textContent = area;

            if (area === selectedGungu) {
                option.selected = true;
            }

            gungu.appendChild(option);
        });
    }

    const savedSido = document.querySelector('#sido_val').value;
    const savedGungu = document.querySelector('#gungu_val').value;

    if (savedSido) {
        sido.value = savedSido;
        fillGungu(savedSido, savedGungu);
    }

    sido.addEventListener('change', function () {
        const selectedSido = this.value;

        fillGungu(selectedSido, '');

        region.value = selectedSido;
        filterForm.submit();
    });

    gungu.addEventListener('change', function () {
        const selectedGungu = this.value;

        region.value = selectedGungu ? selectedGungu : sido.value;
        filterForm.submit();
    });

    document.querySelector('.mc-reset-btn').addEventListener('click', function () {
        region.value = '';
        sido.value = '';
        gungu.innerHTML = '<option value="">시/군/구 전체</option>';
        filterForm.submit();
    });
    
 // 모든 구장 카드를 찾아서 클릭 이벤트를 달아줍니다.
    const stadiumCards = document.querySelectorAll('.stadium-card');

    stadiumCards.forEach(card => {
        card.addEventListener('click', function() {
            // 1. 클릭한 카드에 숨겨둔 데이터(명찰)들을 꺼내옵니다.
            const name = this.dataset.name;       // data-name 값
            const address = this.dataset.address; // data-address 값
            const fee = this.dataset.fee;         // data-fee 값
            const phone = this.dataset.phone;
            const s_stype = this.dataset.type == '1' ? '축구' : '풋살';
            const open_time = this.dataset.openTime;
            const close_time = this.dataset.closeTime;
            const photoSrc = this.dataset.photoSrc;
            
            // 2. 맨 위쪽 '선택된 구장 정보' 영역의 글자를 싹 바꿔치기합니다.
            document.getElementById('selectedName').innerText = name;
            document.getElementById('selectedAddress').innerText = address;
            document.getElementById('selectedFee').innerText = fee + "원";
            document.getElementById('selectedPhone').innerText = phone;
            document.getElementById('selectedType').innerText = s_stype;
            document.getElementById('selectedTime').innerText = open_time + ':00 ~' + close_time + ':00';
        	
            
            // 3. 나중에 폼을 전송할 때 쓰기 위해 숨겨진 input에도 번호를 넣어줍니다.
            document.getElementById('selectedStadiumNum').value = this.dataset.stadiumNum;
            document.getElementById('applyBtnWrap').classList.remove('hidden');
            
            const selectedImage = document.getElementById('selectedImage');
            selectedImage.innerHTML = '';

            if (photoSrc && photoSrc.trim() !== '') {
                const img = document.createElement('img');
                img.src = photoSrc;
                img.alt = '구장 사진';

                img.onerror = function() {
                    selectedImage.innerHTML = '<div class="selected-no-img">NO IMAGE</div>';
                };

                selectedImage.appendChild(img);
            } else {
                selectedImage.innerHTML = '<div class="selected-no-img">NO IMAGE</div>';
            }
        });
    });
    
};
</script>





<div class="mc-page">

  <aside class="mc-sidebar">
    <form id="filterForm" method="get" action="${ctx}/com/match/matchCreateForm.do">
      <input type="hidden" id="region" name="region" value="${param.region}">

      <div class="mc-side-title">
        <span>STEP 01</span>
        <strong>구장 선택</strong>
      </div>

      <div class="mc-fg">
        <div class="mc-fg-label">지역</div>

        <select class="mc-select" id="sido" name="sido">
          <option value="" ${empty param.sido ? 'selected' : ''}>시/도 전체</option>
          <option value="서울특별시" ${param.sido == '서울특별시' ? 'selected' : ''}>서울특별시</option>
          <option value="경기도" ${param.sido == '경기도' ? 'selected' : ''}>경기도</option>
          <option value="인천광역시" ${param.sido == '인천광역시' ? 'selected' : ''}>인천광역시</option>
        </select>

        <select class="mc-select" id="gungu" name="gungu">
          <option value="">시/군/구 전체</option>
        </select>

        <input type="hidden" id="sido_val" value="${param.sido}">
        <input type="hidden" id="gungu_val" value="${param.gungu}">
      </div>

      <button type="button" class="mc-reset-btn">
        <span>↺</span> 필터 초기화
      </button>
    </form>
  </aside>

  <main class="mc-main">

    <div class="mc-top-bar">
      <div>
        <div class="mc-eyebrow">CREATE MATCH</div>
        <h1 class="mc-page-title">매치 개설</h1>
        <p class="mc-page-desc">구장을 선택한 뒤 예약 시간과 매치 정보를 입력하세요.</p>
      </div>

      <a href="${ctx}/com/match/list.do" class="mc-list-link">매치 목록</a>
    </div>

    <%-- 선택한 구장 정보 --%>
    <section id="selectedPanel" class="mc-selected-panel empty">
      <div class="mc-selected-image" id="selectedImage">
        <div class="selected-no-img">구장을 선택하세요</div>
      </div>

      <div class="mc-selected-info">
        <div class="mc-selected-label">SELECTED STADIUM</div>
        <h2 id="selectedName">선택된 구장이 없습니다</h2>

        <p id="selectedDesc" class="mc-selected-desc">
          아래 구장 목록에서 원하는 구장을 선택하면 구장 정보가 표시됩니다.
        </p>

        <div class="mc-selected-grid">
          <div>
            <span>주소</span>
            <strong id="selectedAddress">-</strong>
          </div>

          <div>
            <span>연락처</span>
            <strong id="selectedPhone">-</strong>
          </div>

          <div>
            <span>종목</span>
            <strong id="selectedType">-</strong>
          </div>

          <div>
            <span>운영시간</span>
            <strong id="selectedTime">-</strong>
          </div>

          <div>
			  <span>대관료</span>
			  <strong id="selectedFee">-</strong>
			</div>
			</div>
			
			 <%-- 신청하기 버튼 - 구장 선택 전엔 숨김 --%>
		    <div id="applyBtnWrap" class="mc-apply-wrap hidden">
		      <button type="button" id="showBookingBtn" class="mc-apply-btn"
		              onclick="goToBooking()">
		        <span class="mc-apply-btn-text">이 구장으로 매치 개설하기</span>
		        <span class="mc-apply-btn-arrow">→</span>
		      </button>
		    </div>
		
		  </div>
		</section>

    <%-- 나중에 예약 시간/매치 개설 form에서 사용할 값 --%>
    <input type="hidden" id="selectedStadiumNum" name="stadium_num">

    <div class="mc-section-head">
      <div>
        <h2>구장 목록</h2>
        <p>매치를 개설할 구장을 선택하세요.</p>
      </div>

      <div class="mc-count">
        총 <strong>${count}</strong>개
      </div>
    </div>

    <c:choose>
      <c:when test="${empty list}">
        <div class="mc-empty">
          <div class="mc-empty-icon">🏟️</div>
          <div class="mc-empty-msg">조건에 맞는 구장이 없습니다.</div>
        </div>
      </c:when>

      <c:otherwise>
        <div class="stadium-grid">
          <c:forEach var="s" items="${list}">

			  <c:set var="stadiumPhotoSrc" value="" />
			
			  <c:if test="${not empty s.photo}">
			    <c:choose>
			      <%-- 외부 URL --%>
			      <c:when test="${fn:startsWith(s.photo, 'http://') or fn:startsWith(s.photo, 'https://')}">
			        <c:set var="stadiumPhotoSrc" value="${s.photo}" />
			      </c:when>
			
			      <%-- /upload/a.png, /uploads/stadium/a.png --%>
			      <c:when test="${fn:startsWith(s.photo, '/')}">
			        <c:set var="stadiumPhotoSrc" value="${ctx}${s.photo}" />
			      </c:when>
			
			      <%-- upload/a.png, uploads/stadium/a.png --%>
			      <c:when test="${fn:startsWith(s.photo, 'upload/') or fn:startsWith(s.photo, 'uploads/')}">
			        <c:set var="stadiumPhotoSrc" value="${ctx}/${s.photo}" />
			      </c:when>
			
			      <%-- 파일명만 있는 경우 --%>
			      <c:otherwise>
			        <c:set var="stadiumPhotoSrc" value="${ctx}/upload/${s.photo}" />
			      </c:otherwise>
			    </c:choose>
			  </c:if>
			
			  <div class="stadium-card"
			       data-stadium-num="${s.stadium_num}"
			       data-name="${s.name}"
			       data-address="${s.address}"
			       data-phone="${s.phone}"
			       data-fee="${s.fee}"
			       data-type="${s.s_type}"
			       data-open-time="${s.open_time}"
			       data-close-time="${s.close_time}"
			       data-photo-src="${stadiumPhotoSrc}"
			       data-descri="${s.descri}">

              <div class="stadium-thumb">
				  <c:choose>
				    <c:when test="${not empty stadiumPhotoSrc}">
				      <img src="${stadiumPhotoSrc}" alt="구장 사진"
				           onerror="this.style.display='none';">
				    </c:when>
				    <c:otherwise>
				      <div class="stadium-no-img">NO IMAGE</div>
				    </c:otherwise>
				  </c:choose>

                <div class="stadium-type">
                  <c:choose>
                    <c:when test="${s.s_type == 1}">⚽ 축구</c:when>
                    <c:when test="${s.s_type == 2}">🥅 풋살</c:when>
                  </c:choose>
                </div>
              </div>

              <div class="stadium-body">
                <div class="stadium-name">
                  <c:out value="${s.name}" />
                </div>

                <div class="stadium-address">
                  📍 <c:out value="${s.address}" />
                </div>

                <div class="stadium-meta">
                  <div>
                    <span>운영시간</span>
                    <strong>${s.open_time}:00 ~ ${s.close_time}:00</strong>
                  </div>

                  <div>
                    <span>대관료</span>
                    <strong>
                      <fmt:formatNumber value="${s.fee}" pattern="#,###" />원
                    </strong>
                  </div>
                </div>
              </div>

              <div class="stadium-footer">
                <span>선택하기</span>
                <strong>→</strong>
              </div>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
    <c:if test="${not empty page}">
      <nav class="mc-pagination-wrap" aria-label="구장 목록 페이지 이동">
        ${page}
      </nav>
    </c:if>

  </main>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>