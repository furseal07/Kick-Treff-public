package kr.users.action;

import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class RegisterUserAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		//자바빈(DTO) 생성
		UsersVO users = new UsersVO();
		users.setLogin_id(request.getParameter("id"));
		users.setName(request.getParameter("name"));
		users.setNickname(request.getParameter("nickname"));
		/*
		 * 단방향 해시(hash)를 사용한 것이 표준.
		 * 핵심은 복호화가 불가능한 방식
		 * 
		 * 단방향 예시 : 입력값 -> 고정된 길의 문자열로 변환,
		 *             되돌릴 수 없음(복호화 불가능)
		 * Salt(솔트) : 비밀번호에 랜덤 문자열을 추가해서 해시하는 것
		 * 솔트를 사용함으로써 같은 비밀번호라도 완전히 다른 해시값            
		 */
		String hashedPassword = 
				 BCrypt.hashpw(
						 request.getParameter("passwd"), 
						 BCrypt.gensalt());
		users.setPasswd(hashedPassword);
		
		String year = request.getParameter("year");
		String month = request.getParameter("month");
		String day = request.getParameter("day");
		
		String birthStr = year + "-" + month + "-" + day;
		java.sql.Date birthDate = java.sql.Date.valueOf(birthStr);

		users.setBirth_date(birthDate);
		
		
		users.setPhone(request.getParameter("phone"));
		users.setEmail(request.getParameter("email"));
		users.setZipcode(request.getParameter("zipcode"));
		users.setGender(Integer.parseInt(request.getParameter("gender")));
		users.setAddress_basic(request.getParameter("address1"));
		users.setAddress_detail(request.getParameter("address2"));
		
		UsersDAO dao = UsersDAO.getInstance();
		
		int mainPosition = Integer.parseInt(request.getParameter("mainPosition"));
		
		String subPositions = request.getParameter("subPositions");

		int[] subArr = null;

		if(subPositions != null && !subPositions.isEmpty()){
		    String[] temp = subPositions.split(","); // "1,2,3" → ["1","2","3"]

		    subArr = new int[temp.length];

		    for(int i=0; i<temp.length; i++){
		        subArr[i] = Integer.parseInt(temp[i]); // 문자열 → 숫자 변환
		    }
		}
		
		dao.insertUser(users, mainPosition, subArr);
		
		request.setAttribute("result_title", "회원 가입 완료");
		request.setAttribute("result_msg", "회원 가입이 완료되었습니다.");
		request.setAttribute("result_url", 
				         request.getContextPath()+"/main/main.do");
		
		return "redirect:/main/main.do";
	}
	
}




