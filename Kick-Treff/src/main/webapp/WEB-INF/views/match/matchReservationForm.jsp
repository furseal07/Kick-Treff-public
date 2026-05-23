<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="매치 개설" />
<c:set var="pageCss" value="match-create2.css" />

<%@ include file="/WEB-INF/views/common/header.jsp"%>

<div class="mc2-page">

	<%-- 선택된 구장 배너 --%>
	<c:set var="stadiumBannerPhotoSrc" value="" />

		<c:if test="${not empty stadium.photo}">
		  <c:choose>
		    <%-- 외부 URL --%>
		    <c:when test="${fn:startsWith(stadium.photo, 'http://') or fn:startsWith(stadium.photo, 'https://')}">
		      <c:set var="stadiumBannerPhotoSrc" value="${stadium.photo}" />
		    </c:when>
		
		    <%-- /upload/a.png, /uploads/stadium/a.png --%>
		    <c:when test="${fn:startsWith(stadium.photo, '/')}">
		      <c:set var="stadiumBannerPhotoSrc" value="${ctx}${stadium.photo}" />
		    </c:when>
		
		    <%-- upload/a.png, uploads/stadium/a.png --%>
		    <c:when test="${fn:startsWith(stadium.photo, 'upload/') or fn:startsWith(stadium.photo, 'uploads/')}">
		      <c:set var="stadiumBannerPhotoSrc" value="${ctx}/${stadium.photo}" />
		    </c:when>
		
		    <%-- 파일명만 있는 경우 --%>
		    <c:otherwise>
		      <c:set var="stadiumBannerPhotoSrc" value="${ctx}/upload/${stadium.photo}" />
		    </c:otherwise>
		  </c:choose>
		</c:if>
		
		<div class="mc2-stadium-banner">
		    <c:if test="${not empty stadiumBannerPhotoSrc}">
		        <img src="${stadiumBannerPhotoSrc}"
		             class="mc2-banner-img"
		             alt="구장 사진"
		             onerror="this.style.display='none';">
		    </c:if>
		<div class="mc2-banner-overlay"></div>
		<div class="mc2-banner-info">
			<div class="mc2-banner-eyebrow">SELECTED STADIUM</div>
			<div class="mc2-banner-name">${stadium.name}</div>
			<div class="mc2-banner-meta">
				📍 ${stadium.address} &nbsp;·&nbsp; ${stadium.open_time}:00 ~
				${stadium.close_time}:00 &nbsp;·&nbsp;
				<fmt:formatNumber value="${stadium.fee}" pattern="#,###" />
				원
			</div>
		</div>
		<a href="${ctx}/com/match/matchCreateForm.do"
			class="mc2-banner-change"> 구장 변경 </a>
	</div>

	<div class="mc2-body">

		<%-- STEP 1: 달력 --%>
		<div class="mc2-step">
			<div class="mc2-step-label">
				<span class="mc2-step-num">01</span> 날짜 선택
			</div>
			<div class="mc2-calendar-wrap">
				<%-- 달력 헤더 --%>
				<div class="mc2-cal-header">
					<button type="button" id="prevMonth" class="mc2-cal-nav">‹</button>
					<div id="calTitle" class="mc2-cal-title"></div>
					<button type="button" id="nextMonth" class="mc2-cal-nav">›</button>
				</div>
				<%-- 요일 헤더 --%>
				<div class="mc2-cal-dow">
					<span>일</span><span>월</span><span>화</span> <span>수</span><span>목</span><span>금</span>
					<span class="sat">토</span>
				</div>
				<%-- 날짜 셀 --%>
				<div id="calGrid" class="mc2-cal-grid"></div>
			</div>
			<input type="hidden" id="res_date" name="res_date">
		</div>

		<%-- STEP 2: 시간 슬롯 --%>
		<div class="mc2-step" id="step2" style="display: none;">
			<div class="mc2-step-label">
				<span class="mc2-step-num">02</span> 시간 선택 <span
					id="selectedDateLabel" class="mc2-step-sub"></span>
			</div>
			<div id="slotArea" class="mc2-slot-area">
				<div class="mc2-slot-loading">시간 불러오는 중...</div>
			</div>
			<input type="hidden" id="res_time" name="res_time">
		</div>

		<%-- STEP 3: 매치 개설 폼 --%>
		<div class="mc2-step" id="step3" style="display: none;">
			<div class="mc2-step-label">
				<span class="mc2-step-num">03</span> 매치 정보 입력
			</div>
			<%-- 전송/제출 --%>
			<form id="matchForm" method="post"
				action="${ctx}/com/match/insertMatch.do">
				<input type="hidden" name="stadium_num" value="${stadium.stadium_num}"> 
					<input type="hidden" id="form_res_date" name="res_date"> 
					<input type="hidden" id="form_res_time" name="res_time">

				<div class="mc2-form-group">
					<label class="mc2-label">매치 제목</label> <input type="text"
						name="match_title" class="mc2-input"
						placeholder="ex) FC 망원 vs 상대팀 모집" maxlength="50" required>
				</div>

				<div class="mc2-form-row">
					<div class="mc2-form-group">
						<label class="mc2-label">모집 인원 (팀당)</label> <select name="pnum"
							class="mc2-input" required>
							<option value="">선택</option>
							<option value="5">5명 (5vs5)</option>
							<option value="6">6명 (6vs6)</option>
							<option value="7">7명 (7vs7)</option>
							<option value="11">11명 (11vs11)</option>
						</select>
					</div>
					<div class="mc2-form-group">
						<label class="mc2-label">티어 제한</label> <select name="tier"
							class="mc2-input" required>
							<option value="1">🥉 Bronze</option>
							<option value="2">🥈 Silver</option>
							<option value="3">🥇 Gold</option>
							<option value="4">💎 Platinum</option>
							<option value="5">👑 Diamond</option>
						</select>
					</div>
				</div>

				<%-- 선택 요약 --%>
				<div class="mc2-summary">
					<div class="mc2-summary-item">
						<span>구장</span> <strong>${stadium.name}</strong>
					</div>
					<div class="mc2-summary-item">
						<span>날짜</span> <strong id="summaryDate">-</strong>
					</div>
					<div class="mc2-summary-item">
						<span>시간</span> <strong id="summaryTime">-</strong>
					</div>
				</div>

				<button type="button" class="mc2-submit-btn" onclick="form_submit()">
					<span>매치 개설하기</span> <span>→</span>
				</button>
			</form>
		</div>

	</div>
</div>

<script>
const ctx        = '${ctx}';
const stadiumNum = '${stadium.stadium_num}';
const openTime   = ${stadium.open_time};
const closeTime  = ${stadium.close_time};

// ── 달력 ─────────────────────────────────────────────────
let currentYear, currentMonth;

function initCalendar() {
    const today = new Date();				//년-월-일
    currentYear  = today.getFullYear();		//년
    currentMonth = today.getMonth();		//월
    renderCalendar();
}

function renderCalendar() {
    const title   = document.getElementById('calTitle');
    const grid    = document.getElementById('calGrid');
    const today   = new Date();
    today.setHours(0,0,0,0);

    title.textContent =
        currentYear + '년 ' + (currentMonth + 1) + '월';

    grid.innerHTML = '';

    // 1일 요일
    const firstDay = new Date(currentYear, currentMonth, 1).getDay();
    // 마지막 날
    const lastDate = new Date(currentYear, currentMonth + 1, 0).getDate();

    // 빈 셀(1전까지 빈칸채우기)
    for (let i = 0; i < firstDay; i++) {
        const empty = document.createElement('div');
        empty.className = 'mc2-cal-cell empty';
        grid.appendChild(empty);
    }

    // 날짜 셀
    for (let d = 1; d <= lastDate; d++) {
        const cell = document.createElement('div');
        cell.className = 'mc2-cal-cell';
        cell.textContent = d;

        const cellDate = new Date(currentYear, currentMonth, d);
        cellDate.setHours(0,0,0,0);

        // 오늘 이전은 비활성
        if (cellDate < today) {
            cell.classList.add('disabled');
        } else {
            cell.addEventListener('click', function () {
                // 선택 표시
                document.querySelectorAll('.mc2-cal-cell.selected')
                        .forEach(c => c.classList.remove('selected'));
                this.classList.add('selected');

                // 날짜 포맷 YYYY-MM-DD
                const mm = String(currentMonth + 1).padStart(2, '0');		//문자열로 변환 -> 2자리 수 빈자리 0으로 채우기
                const dd = String(d).padStart(2, '0');
                const dateStr = currentYear + '-' + mm + '-' + dd;

                document.getElementById('res_date').value = dateStr;

                // 날짜 레이블
                document.getElementById('selectedDateLabel').textContent =
                    '— ' + (currentMonth + 1) + '월 ' + d + '일';

                // STEP 2 표시 + 슬롯 로드
                document.getElementById('step2').style.display = 'block';
                document.getElementById('step3').style.display = 'none';
                loadSlots(dateStr);

                document.getElementById('step2')
                        .scrollIntoView({ behavior: 'smooth' });
            });
        }

        // 일요일
        const dow = cellDate.getDay();
        if (dow === 0) cell.classList.add('sun');
        if (dow === 6) cell.classList.add('sat');

        grid.appendChild(cell);
    }
}

document.getElementById('prevMonth').addEventListener('click', function () {
    currentMonth--;
    if (currentMonth < 0) { currentMonth = 11; currentYear--; }
    renderCalendar();
});

document.getElementById('nextMonth').addEventListener('click', function () {
    currentMonth++;
    if (currentMonth > 11) { currentMonth = 0; currentYear++; }
    renderCalendar();
});

// ── 슬롯 로드 ─────────────────────────────────────────────
function loadSlots(dateStr) {
    const slotArea = document.getElementById('slotArea');
    slotArea.innerHTML = '<div class="mc2-slot-loading">시간 불러오는 중...</div>';

    fetch(ctx + '/com/match/slots.do?stadium_num=' + stadiumNum + '&res_date=' + dateStr)
        .then(res => res.json())
        .then(data => renderSlots(data.res_time, dateStr))
        .catch(() => renderSlots([], dateStr));	//dataStr = (문자열)년-월-일
}

function renderSlots(reservedTimes,dateStr) {
    const slotArea = document.getElementById('slotArea');
    slotArea.innerHTML = '';

    let current = openTime;
    let hasAvailable = false;

    while (current < closeTime) {
        const next     = Math.min(current + 2, closeTime);
        const slotTime = pad(current) + pad(next);		//10		12
        const label    = pad(current) + ':00 ~ ' + pad(next) + ':00';
        const isReserved = reservedTimes.includes(slotTime);

        const btn = document.createElement('button');
        btn.type        = 'button';
        btn.textContent = label;
		
        if (isReserved) {
            btn.className = 'mc2-slot reserved';
            btn.disabled  = true;
        } else {
            btn.className = 'mc2-slot available';
            hasAvailable  = true;
            btn.addEventListener('click', function () {
                document.querySelectorAll('.mc2-slot.selected')
                        .forEach(b => b.classList.remove('selected'));
                this.classList.add('selected');

                // hidden input 세팅
                document.getElementById('res_time').value       = slotTime;
                document.getElementById('form_res_date').value  = dateStr;		//String 년-월-일
                document.getElementById('form_res_time').value  = slotTime;		//String 1012

                // 요약 업데이트
                const parts = dateStr.split('-');
                document.getElementById('summaryDate').textContent =
                    parts[1] + '월 ' + parts[2] + '일';
                document.getElementById('summaryTime').textContent = label;

                // STEP 3 표시
                document.getElementById('step3').style.display = 'block';
                document.getElementById('step3')
                        .scrollIntoView({ behavior: 'smooth' });
            });
        }

        slotArea.appendChild(btn);
        current = next;
    }

    if (!hasAvailable) {
        slotArea.innerHTML =
            '<div class="mc2-slot-empty">이 날짜는 예약 가능한 시간이 없습니다.</div>';
    }
}

function pad(n) {
    return n < 10 ? '0' + n : '' + n;
}


function form_submit(){
	const res_time = document.querySelector('#form_res_time').value.substring(0,2);
	const form_now = new Date();
	const hours = String(form_now.getHours()).padStart(2,'0');
	
	const yyyy = form_now.getFullYear();
    const mm = String(form_now.getMonth() + 1).padStart(2, '0');
    const dd = String(form_now.getDate()).padStart(2, '0');
    const todayStr = yyyy + '-' + mm + '-' + dd;
    
    const selectedDate = document.getElementById('form_res_date').value;
	
    if (selectedDate === todayStr && res_time <= hours) {
        	alert('이미 지나간 시간은 예약할 수 없습니다.');
        	return;
    	}
    document.getElementById('matchForm').submit();
}

function form_submit() {
    const form = document.getElementById('matchForm');

    const matchTitle = form.querySelector('input[name="match_title"]').value.trim();
    const pnum = form.querySelector('select[name="pnum"]').value;
    const tier = form.querySelector('select[name="tier"]').value;

    const selectedDate = document.getElementById('form_res_date').value;
    const selectedTime = document.getElementById('form_res_time').value;

    // 1. 날짜 선택 확인
    if (!selectedDate) {
        alert('날짜를 선택하세요.');
        document.getElementById('step1')?.scrollIntoView({ behavior: 'smooth' });
        return;
    }

    // 2. 시간 선택 확인
    if (!selectedTime) {
        alert('시간을 선택하세요.');
        document.getElementById('step2').scrollIntoView({ behavior: 'smooth' });
        return;
    }

    // 3. 제목 확인
    if (!matchTitle) {
        alert('매치 제목을 입력하세요.');
        form.querySelector('input[name="match_title"]').focus();
        return;
    }

    if (matchTitle.length < 2) {
        alert('매치 제목은 2자 이상 입력하세요.');
        form.querySelector('input[name="match_title"]').focus();
        return;
    }

    if (matchTitle.length > 50) {
        alert('매치 제목은 50자 이하로 입력하세요.');
        form.querySelector('input[name="match_title"]').focus();
        return;
    }

    // 4. 모집 인원 확인
    if (!pnum) {
        alert('모집 인원을 선택하세요.');
        form.querySelector('select[name="pnum"]').focus();
        return;
    }

    // 5. 티어 확인
    if (!tier) {
        alert('티어를 선택하세요.');
        form.querySelector('select[name="tier"]').focus();
        return;
    }

    // 6. 오늘 날짜의 지난 시간 방지
    const now = new Date();

    const yyyy = now.getFullYear();
    const mm = String(now.getMonth() + 1).padStart(2, '0');
    const dd = String(now.getDate()).padStart(2, '0');
    const todayStr = yyyy + '-' + mm + '-' + dd;

    const startHour = Number(selectedTime.substring(0, 2));
    const nowHour = now.getHours();

    if (selectedDate === todayStr && startHour <= nowHour) {
        alert('이미 지나간 시간은 예약할 수 없습니다.');
        return;
    }

    // 7. 최종 확인
    if (!confirm('매치를 개설하시겠습니까?')) {
        return;
    }

    form.submit();
}
// 초기 달력 렌더링
initCalendar();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp"%>