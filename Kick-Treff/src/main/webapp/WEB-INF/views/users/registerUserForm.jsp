<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%-- 페이지 메타 정보 --%>
<c:set var="pageTitle" value="페이지 제목" />
<c:set var="activeNav" value="match" />  <%-- home/about/match/team/rank/community --%>

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/layout.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/components.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/base.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/JW.css">
<script type="text/javascript" src="${pageContext.request.contextPath}/js/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
$(function(){
	let idChecked = 0;
	let nickChecked = 0;
	let emailChecked =0;
	
	//아이디 중복 체크
	$('#id_check').click(function(){
		if(!/^[A-Za-z0-9]{4,12}$/.test($('#id').val())){
			$('#msg_id').css('color','red')
			            .text('영문 또는 숫자,4자~12자 사용');
			$('#id').val('').focus();
			return;
		}
		//서버와 통신
		$.ajax({
			url:'checkId.do',
			type:'post',
			data:{id:$('#id').val()},
			dataType:'json',
			success:function(param){
				if(param.result == 'notFound'){
					idChecked = 1;
					$('#msg_id').css('color','#FFF')
					            .text('등록 가능');
				}else if(param.result == 'duplicated'){
					idChecked = 0;
					$('#msg_id').css('color','red')
					            .text('중복된 ID');
					$('#id').val('').focus();
				}else{
					idChecked = 0;
					alert('아이디 중복 체크 오류 발생');
				}
			},
			error:function(){
				idChecked = 0;
				alert('네트워크 오류 발생');
			}
		});
	});
	
	//닉네임 중복 체크
	$('#nickname_check').click(function(){
		$.ajax({
			url:'checkNickname.do',
			type:'post',
			data:{nickname:$('#nickname').val()},
			dataType:'json',
			success:function(param){
				if(param.result == 'notFound'){
					nickChecked = 1;
					$('#msg_nickname').css('color','#FFF')
					            .text('등록 가능');
				}else if(param.result == 'duplicated'){
					nickChecked = 0;
					$('#msg_nickname').css('color','red')
					            .text('중복된 닉네임');
					$('#nickname').val('').focus();
				}else{
					nickChecked = 0;
					alert('닉네임 중복 체크 오류 발생');
				}
			},
			error:function(){
				nickChecked = 0;
				alert('네트워크 오류 발생');
			}
		});
		
		
	})
	//이메일 중복 체크
		$('#email_check').click(function(){
		$.ajax({
			url:'checkEmail.do',
			type:'post',
			data:{email:$('#email').val()},
			dataType:'json',
			success:function(param){
				if(param.result == 'notFound'){
					emailChecked = 1;
					$('#msg_email').css('color','#FFF')
					            .text('사용가능');
				}else if(param.result == 'duplicated'){
					emailChecked = 0;
					$('#msg_email').css('color','red')
					            .text('해당 이메일로 등록된 계정이 이미 존재합니다');
					$('#email').val('').focus();
				}else{
					emailChecked = 0;
					alert('이메일 중복 체크 오류 발생');
				}
			},
			error:function(){
				emailChecked = 0;
				alert('네트워크 오류 발생');
			}
		});
		
		
	});
	
	
	
	
	
	
	
	//입력창에 입력할 때 초기화
	$('.input-check').on('input',function(){
		if($(this).attr('id') == 'id'){
			idChecked = 0;
		}
		$('#msg_' + $(this).attr('id')).text('');
	});
	
	//입력한 데이터 전송
	$('#register_form').submit(function(event){
		let isValid = true;
		//모든 에러 텍스트 초기화
		$('span[id^=msg]').text('');
		
		//비밀번호 2차 체크
		if($('#passwd').val() != $('#passwd2').val())
			{ 
			$('#msg_passwd').css('color','red')
					            .text('두 비밀번호가 다릅니다.')
			$('#passwd').focus();
			isValid = false;
			
			}
		
		if(!main){
		    alert('주 포지션을 선택하세요');
		    isValid = false;
		}
		
		let requiredChecks = document.querySelectorAll('.required-check');
		let allChecked = true;
		
		requiredChecks.forEach(chk => {
		    if (!chk.classList.contains('active')) {
		        allChecked = false;
		    }
		});

		if (!allChecked) {
		    alert('필수 약관에 동의해야 합니다.');
		    isValid = false;
		}
		
		
		$('.input-check[required]').each(function(index,item){
			if($(item).val().trim()==''){
				$('#msg_' + $(item).attr('id')).css('color','red')
				                               .text('필수 입력');
				//반복은 처리하고 submit를 되지 않도록 처리
				isValid = false;
			}
			
			if($(item).attr('id') == 'id' 
				&& !/^[A-Za-z0-9]{4,12}$/.test($('#id').val())){
				$('#msg_' + $(item).attr('id')).css('color','red')
				                               .text(
				                       '영문 또는 숫자,4자~12자 사용');
				$('#id').val('');
				isValid = false;
			}
			
			if($(item).attr('id') == 'email' 
				   && !/^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test($('#email').val())){
				    
				    $('#msg_email').css('color','red')
				                   .text('올바른 이메일 형식이 아닙니다.');
				    $('#email').focus();
				    isValid = false;
				}
			
			if($(item).attr('id') == 'id' 
					            && idChecked == 0 && nickChecked == 0 && emailChecked == 0){
				$('#msg_' + $(item).attr('id')).css('color','red')
				                               .text('중복 체크 필수');
				isValid = false;
			}
			
			if($(item).attr('id') == 'zipcode'
					 && !/^[0-9]{5}$/.test($('#zipcode').val())){
				$('#msg_' + $(item).attr('id')).css('color','red')
				                               .text('입력 필수(숫자5자리)');
				$('#zipcode').val('');
				isValid = false;
			}		
		});//end of each
		$('#mainPosition').val(main);
		$('#subPositions').val(subs.join(','));
		//하나라도 유효하지 않으면 submit 막기
		if(!isValid){
			event.preventDefault();
		}	
		
	});//end of submit
});
</script>


  <%-- 페이지 헤더 (큰 제목) --%>
  <div class="pg-header">
    <div class="pg-eyebrow">신규 회원가입</div>
    <h1 class="pg-title">JOIN
    <br>
    Kick
    <span class="invert">-Treff</span></h1>
    <p class="pg-desc">지금 가입하고 팀을 찾거나 직접 창단하세요.</p>
  </div>

  <%-- 본문 --%>
  <div class="kt-shell">
  
  <aside class="kt-sidebar">

    <div class="sb-group-title">MAIN</div>

    <div class="sb-item on">Dashboard</div>
    <div class="sb-item">Matches</div>
    <div class="sb-item">Teams</div>

    <div class="sb-group-title">COMMUNITY</div>

    <div class="sb-item">Posts</div>
    <div class="sb-item">Chat</div>

  </aside>
  
    <main class="kt-shell-main">
  	<div class="section-header">
  <div class="section-title">01 기본정보</div>
</div>
  	<form id="register_form" action="registerUser.do"
		       method="post">
			<ul>
				<li>
					<label for="name">이름</label>
					<input type="text" name="name" id="name"
					  maxlength="10" class="input-check bs-input" required>
					<span id="msg_name"></span>  
				</li>
				<li>
					<label for="birth_date">생년월일</label>
					<select name="year" class="bs-select input-check" required>
					<option value="">년도 선택</option>
					<%
						int startYear = 1950;
						int currentYear = 2026;	
					
						for (int year = currentYear; year >= startYear; year--)
						{
							
					
					%>
						<option value="<%=year%>"><%=year %></option>
					<%
						}
					%> 
					</select>
					<select name="month" class="bs-select input-check" required>
					<option value="">월 선택</option>
					<%
					
						for (int m=1; m <=12; m++)
						{
							String value = String.format("%02d", m);
					
					%>
						<option value="<%=value%>"><%=value %></option>
					<%
						}
					%> 
					</select>
					
					<select name="day" class="bs-select input-check" required>
					<option value="">일 선택</option>
					<%
					
						for (int m=1; m <=31; m++)
						{
							String value = String.format("%02d", m);
					
					%>
						<option value="<%=value%>"><%=value %></option>
					<%
						}
					%> 
					</select>
				</li>
				
				<li>
				<div class="gender-section">
  				<label>성별 <span class="required">필수</span></label>

  				<div class="gender-group">
    			<div class="gender-btn selected" data-gender="1">남성</div>
   				 <div class="gender-btn" data-gender="2">여성</div>
  				</div>
				</div>

				<input type="hidden" name="gender" id="gender">
				
				
				</li>
				<li>
					<label for="id">아이디</label>
					<input type="text" name="id" id="id"
					  maxlength="12" autocomplete="off"
					  class="input-check bs-input" required>
					<input type="button" value="중복 확인"
					    id="id_check">
					<span id="msg_id"></span>
					<div class="form-notice">*영문 또는 숫자(4자~12자)</div>      
				</li>
			<li>
					<label for="nickname">닉네임</label>
					<input type="text" name="nickname" id="nickname"
					  maxlength="12" autocomplete="off"
					  class="input-check bs-input" required>
					<input type="button" value="중복 확인"
					    id="nickname_check">
					<span id="msg_nickname"></span>  
				</li>
			
				<li>
					<label for="passwd">비밀번호</label>
					<input type="password" name="passwd" id="passwd"
					  maxlength="12" class="input-check bs-input" required>
					<span id="msg_passwd"></span>  
				</li>
					<li>
					<label for="passwd2">비밀번호 확인</label>
					<input type="password" name="passwd2" id="passwd2"
					  maxlength="12" class="input-check bs-input" placeholder="비밀번호 입력" required>
					<span id="msg_passwd"></span>  
				</li>
				</ul>
				
				<div class="section-header">
  				<div class="section-title">02 연락처</div>
				</div>
				<ul>
				<li>
					<label for="phone">전화번호</label>
					<input type="text" name="phone" id="phone"
					  maxlength="15" class="input-check bs-input" required>
				</li>
				<li>
					<label for="email">이메일</label>
					<input type="email" name="email" id="email"
					  maxlength="50" class="input-check bs-input" required>
					  <input type="button" value="중복 확인"
					    id="email_check">
					<span id="msg_email"></span>  
				</li>
			</ul>	
				<div class="section-header">
 				 <div class="section-title">03 주소</div>
				</div>
				<ul>
				<li>
					<label for="zipcode">우편번호</label>
					<input type="text" name="zipcode" id="zipcode"
					  maxlength="5" autocomplete="off" 
					  class="input-check bs-input" required>
					<input type="button" onclick="execDaumPostcode()"
					                    value="우편번호 찾기">  
					<span id="msg_zipcode"></span>  
				</li>
				<li>
					<label for="address1">주소</label>
					<input type="text" name="address1" id="address1"
					  maxlength="50" class="input-check bs-input" required>
					<span id="msg_address1"></span>  
				</li>
				<li>
					<label for="address2">나머지 주소</label>
					<input type="text" name="address2" id="address2"
					  maxlength="30" class="input-check bs-input">
					<span id="msg_address2"></span>  
				</li>
				</ul>
				<div class="section-header">
  <div class="section-title">04 포지션</div>
</div>
	<ul>
				<li>
					<label for="main position">주 포지션</label>
					<!-- 주 포지션 -->
<div class="section">
  <div class="label">
    <div>
      주 포지션 <span class="badge">1개 필수</span>
    </div>
    <p>가장 잘하는 포지션<br>프로필에 메인으로 표시</p>
  </div>

  <div class="pos-grid main-grid">
    <div class="pos-pill" data-pos="1">
      <strong>GK</strong><small>골키퍼</small>
      <div class="mark">주</div>
    </div>
    <div class="pos-pill" data-pos="2">
      <strong>DF</strong><small>수비수</small>
      <div class="mark">주</div>
    </div>
    <div class="pos-pill" data-pos="3">
      <strong>MF</strong><small>미드필더</small>
      <div class="mark">주</div>
    </div>
    <div class="pos-pill" data-pos="4">
      <strong>FW</strong><small>공격수</small>
      <div class="mark">주</div>
    </div>
  </div>
  <input type="hidden" name="mainPosition" id="mainPosition">
</div>
		
				</li>
				
				<li>
				<!-- 부 포지션 -->
<div class="section">
  <div class="label">
    <div>
      부 포지션 <span class="badge">최대 3개</span>
    </div>
    <p>주 포지션 외 선택 가능<br>(중복 불가)</p>
  </div>

  <div class="pos-grid sub-grid">
    <div class="pos-pill" data-pos="1"><strong>GK</strong><div class="mark">부</div></div>
    <div class="pos-pill" data-pos="2"><strong>DF</strong><div class="mark">부</div></div>
    <div class="pos-pill" data-pos="3"><strong>MF</strong><div class="mark">부</div></div>
    <div class="pos-pill" data-pos="4"><strong>FW</strong><div class="mark">부</div></div>
  </div>
</div>
		<input type="hidden" name="subPositions" id="subPositions">		
				
				
</li>
</ul>

<ul>
<li>
<div class="agree-box">

  <!-- 전체 동의 -->
  <div class="agree-row agree-all">
    <div class="left">
      <div class="check" id="checkAll"></div>
      <div class="label">전체 동의</div>
    </div>
    <div class="arrow">필수 + 선택 항목 포함</div>
  </div>

  <!-- 필수 -->
  <div class="agree-row">
    <div class="left">
      <div class="check sub-check required-check"></div>
      <div class="label">서비스 이용약관에 동의합니다</div>
    </div>
    <div>
      <span class="tag required">필수</span>
      <span class="arrow">›</span>
    </div>
  </div>

  <div class="agree-row">
    <div class="left">
      <div class="check sub-check required-check"></div>
      <div class="label">개인정보 수집 및 이용에 동의합니다</div>
    </div>
    <div>
      <span class="tag required">필수</span>
      <span class="arrow">›</span>
    </div>
  </div>

  <!-- 선택 -->
  <div class="agree-row">
    <div class="left">
      <div class="check sub-check"></div>
      <div class="label">마케팅 및 이벤트 알림 수신에 동의합니다</div>
    </div>
    <div>
      <span class="tag">선택</span>
      <span class="arrow">›</span>
    </div>
  </div>

</div>

</li>
</ul>

			<div class="align-center">
				<input type="submit" value="등록">
				<input type="button" value="홈으로"
				  onclick="location.href='${pageContext.request.contextPath}/main/main.do'">
			</div>      
		</form>
		<!-- 우편번호 처리 시작 -->	
<!-- iOS에서는 position:fixed 버그가 있음, 적용하는 사이트에 맞게 position:absolute 등을 이용하여 top,left값 조정 필요 -->
<div id="layer" style="display:none;position:fixed;overflow:hidden;z-index:1;-webkit-overflow-scrolling:touch;">
<img src="//t1.daumcdn.net/postcode/resource/images/close.png" id="btnCloseLayer" style="cursor:pointer;position:absolute;right:-3px;top:-3px;z-index:1" onclick="closeDaumPostcode()" alt="닫기 버튼">
</div>

<script src="//t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
<script>
    // 우편번호 찾기 화면을 넣을 element
    var element_layer = document.getElementById('layer');

    function closeDaumPostcode() {
        // iframe을 넣은 element를 안보이게 한다.
        element_layer.style.display = 'none';
    }

    function execDaumPostcode() {
        new daum.Postcode({
            oncomplete: function(data) {
                // 검색결과 항목을 클릭했을때 실행할 코드를 작성하는 부분.

                // 각 주소의 노출 규칙에 따라 주소를 조합한다.
                // 내려오는 변수가 값이 없는 경우엔 공백('')값을 가지므로, 이를 참고하여 분기 한다.
                var addr = ''; // 주소 변수
                var extraAddr = ''; // 참고항목 변수

                //사용자가 선택한 주소 타입에 따라 해당 주소 값을 가져온다.
                if (data.userSelectedType === 'R') { // 사용자가 도로명 주소를 선택했을 경우
                    addr = data.roadAddress;
                } else { // 사용자가 지번 주소를 선택했을 경우(J)
                    addr = data.jibunAddress;
                }

                // 사용자가 선택한 주소가 도로명 타입일때 참고항목을 조합한다.
                if(data.userSelectedType === 'R'){
                    // 법정동명이 있을 경우 추가한다. (법정리는 제외)
                    // 법정동의 경우 마지막 문자가 "동/로/가"로 끝난다.
                    if(data.bname !== '' && /[동|로|가]$/g.test(data.bname)){
                        extraAddr += data.bname;
                    }
                    // 건물명이 있고, 공동주택일 경우 추가한다.
                    if(data.buildingName !== '' && data.apartment === 'Y'){
                        extraAddr += (extraAddr !== '' ? ', ' + data.buildingName : data.buildingName);
                    }
                    // 표시할 참고항목이 있을 경우, 괄호까지 추가한 최종 문자열을 만든다.
                    if(extraAddr !== ''){
                        extraAddr = ' (' + extraAddr + ')';
                    }
                    //(주의)address1에 참고항목이 보여지도록 수정
                    // 조합된 참고항목을 해당 필드에 넣는다.
                    //(수정) document.getElementById("address2").value = extraAddr;
                
                } 
                //(수정) else {
                //(수정)    document.getElementById("address2").value = '';
                //(수정) }

                // 우편번호와 주소 정보를 해당 필드에 넣는다.
                document.getElementById('zipcode').value = data.zonecode;
                //(수정) + extraAddr를 추가해서 address1에 참고항목이 보여지도록 수정
                document.getElementById("address1").value = addr + extraAddr;
                // 커서를 상세주소 필드로 이동한다.
                document.getElementById("address2").focus();
                
                //주소 안내 메시지 초기화
                document.getElementById('zipcode').dispatchEvent(new Event('input'));
                document.getElementById('address1').dispatchEvent(new Event('input'));

                // iframe을 넣은 element를 안보이게 한다.
                // (autoClose:false 기능을 이용한다면, 아래 코드를 제거해야 화면에서 사라지지 않는다.)
                element_layer.style.display = 'none';
            },
            width : '100%',
            height : '100%',
            maxSuggestItems : 5
        }).embed(element_layer);

        // iframe을 넣은 element를 보이게 한다.
        element_layer.style.display = 'block';

        // iframe을 넣은 element의 위치를 화면의 가운데로 이동시킨다.
        initLayerPosition();
    }

    // 브라우저의 크기 변경에 따라 레이어를 가운데로 이동시키고자 하실때에는
    // resize이벤트나, orientationchange이벤트를 이용하여 값이 변경될때마다 아래 함수를 실행 시켜 주시거나,
    // 직접 element_layer의 top,left값을 수정해 주시면 됩니다.
    function initLayerPosition(){
        var width = 300; //우편번호서비스가 들어갈 element의 width
        var height = 400; //우편번호서비스가 들어갈 element의 height
        var borderWidth = 5; //샘플에서 사용하는 border의 두께

        // 위에서 선언한 값들을 실제 element에 넣는다.
        element_layer.style.width = width + 'px';
        element_layer.style.height = height + 'px';
        element_layer.style.border = borderWidth + 'px solid';
        // 실행되는 순간의 화면 너비와 높이 값을 가져와서 중앙에 뜰 수 있도록 위치를 계산한다.
        element_layer.style.left = (((window.innerWidth || document.documentElement.clientWidth) - width)/2 - borderWidth) + 'px';
        element_layer.style.top = (((window.innerHeight || document.documentElement.clientHeight) - height)/2 - borderWidth) + 'px';
    }
</script>
<!-- 우편번호 처리 끝 -->	
		</main>
</div>
		
<script>
const mainPills = document.querySelectorAll(".main-grid .pos-pill");
const subPills = document.querySelectorAll(".sub-grid .pos-pill");

let main = null;
let subs = [];

// 주 포지션
mainPills.forEach(pill => {
  pill.addEventListener("click", () => {
    mainPills.forEach(p => p.classList.remove("selected", "main"));

    pill.classList.add("selected", "main");
    main = pill.dataset.pos;

    updateSubDisabled();
  });
});

// 부 포지션
subPills.forEach(pill => {
  pill.addEventListener("click", () => {
    const val = pill.dataset.pos;

    if (subs.includes(val)) {
      subs = subs.filter(v => v !== val);
    } else {
      if (subs.length >= 3) return;
      subs.push(val);
    }

    renderSubs();
  });
});

function renderSubs() {
  subPills.forEach(p => {
    const val = p.dataset.pos;
    const selected = subs.includes(val);

    p.classList.toggle("selected", selected);
    p.classList.toggle("sub", selected);
  });

}

function updateSubDisabled() {
  subPills.forEach(p => {
    const val = p.dataset.pos;

    if (val === main) {
      p.classList.add("disabled");
      subs = subs.filter(v => v !== val);
    } else {
      p.classList.remove("disabled");
    }
  });

  renderSubs();
}
</script>
<script>
const checkAll = document.getElementById("checkAll");
const subs2 = document.querySelectorAll(".sub-check");

// 전체 동의 클릭
checkAll.addEventListener("click", () => {
  const isActive = checkAll.classList.toggle("active");

  subs2.forEach(chk => {
    chk.classList.toggle("active", isActive);
  });
});

// 개별 클릭
subs2.forEach(chk => {
  chk.addEventListener("click", () => {
    chk.classList.toggle("active");

    // 전체 체크 상태 갱신
    const allChecked = [...subs2].every(c => c.classList.contains("active"));
    checkAll.classList.toggle("active", allChecked);
  });
});
</script>
			
 <script>
 
 const genderBtns = document.querySelectorAll(".gender-btn");
 const genderInput = document.getElementById("gender");

 // 초기값 (남성 선택 상태라면)
 genderInput.value = "1";

 genderBtns.forEach(btn => {
   btn.addEventListener("click", () => {

     // 기존 선택 제거
     genderBtns.forEach(b => b.classList.remove("selected"));

     // 선택
     btn.classList.add("selected");

     // 값 저장
     genderInput.value = btn.dataset.gender;
   });
 });
 
 </script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
//