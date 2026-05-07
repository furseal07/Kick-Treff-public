<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<script>
window.onload = function () {

    const areaData = {
        "서울특별시": ["강남구", "마포구", "양천구", "송파구", "강서구"],
        "경기도": ["수원시", "안양시", "성남시", "고양시", "부천시"],
        "인천광역시": ["남동구", "부평구", "연수구", "계양구"]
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

    // 구장 카드 선택
    document.querySelectorAll('.stadium-card').forEach(function (card) {
        card.addEventListener('click', function () {

            document.querySelectorAll('.stadium-card').forEach(function (item) {
                item.classList.remove('selected');
            });

            this.classList.add('selected');

            const stadiumNum = this.dataset.stadiumNum;
            const name = this.dataset.name;
            const address = this.dataset.address;
            const phone = this.dataset.phone;
            const fee = this.dataset.fee;
            const type = this.dataset.type;
            const openTime = this.dataset.openTime;
            const closeTime = this.dataset.closeTime;
            const photo = this.dataset.photo;
            const descri = this.dataset.descri;

            document.querySelector('#selectedStadiumNum').value = stadiumNum;

            document.querySelector('#selectedPanel').classList.remove('empty');
            document.querySelector('#selectedName').textContent = name;
            document.querySelector('#selectedAddress').textContent = address;
            document.querySelector('#selectedPhone').textContent = phone;
            document.querySelector('#selectedFee').textContent = Number(fee).toLocaleString() + '원';
            document.querySelector('#selectedType').textContent = type === '1' ? '축구' : '풋살';
            document.querySelector('#selectedTime').textContent = openTime + ':00 ~ ' + closeTime + ':00';
            document.querySelector('#selectedDesc').textContent = descri || '등록된 구장 소개가 없습니다.';

            const selectedImg = document.querySelector('#selectedImage');

            if (photo) {
                selectedImg.innerHTML =
                    '<img src="${ctx}/upload/' + photo + '" alt="구장 사진">';
            } else {
                selectedImg.innerHTML = '<div class="selected-no-img">NO IMAGE</div>';
            }
        });
    });
};
</script>

<c:set var="pageTitle" value="매치 개설" />
<c:set var="activeNav" value="match" />
<c:set var="pageCss" value="match-create.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="mc-page">

  <aside class="mc-sidebar">
    <form id="filterForm" method="get" action="${ctx}/usr/match/createForm.do">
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
            <div class="stadium-card"
                 data-stadium-num="${s.stadium_num}"
                 data-name="${s.name}"
                 data-address="${s.address}"
                 data-phone="${s.phone}"
                 data-fee="${s.fee}"
                 data-type="${s.s_type}"
                 data-open-time="${s.open_time}"
                 data-close-time="${s.close_time}"
                 data-photo="${s.photo}"
                 data-descri="${s.descri}">

              <div class="stadium-thumb">
                <c:choose>
                  <c:when test="${not empty s.photo}">
                    <img src="${ctx}/upload/${s.photo}" alt="구장 사진">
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

  </main>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>