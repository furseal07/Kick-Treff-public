package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;


public class LoginUserAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

		String id = request.getParameter("login_id");
		String passwd = request.getParameter("passwd");

		UsersDAO dao = UsersDAO.getInstance();
		UsersVO vo = dao.checkMember(id);
		
		boolean check = false;

		if(vo!= null){//비밀번호 체크
			check = vo.isCheckedPassword(passwd);
			//정지회원의 경우 상태 표시
			request.setAttribute("status", vo.getStatus());
		}

		//로그인 성공
		if (check){
			if (vo.getStatus() == 2 || vo.getStatus() == 3) {
				request.setAttribute("status", vo.getStatus());
				//마지막 로그인 시간 갱신
				return "users/login.jsp"; // 
			}
			HttpSession session = request.getSession();
			dao.updateLastLogin(vo.getUser_num());

			session.setAttribute("user_num", vo.getUser_num());
			session.setAttribute("user_id", vo.getLogin_id());
			session.setAttribute("user_status", vo.getStatus());
			session.setAttribute("loginUser", vo);
			/*
             * 클럽 세션 정보 저장
             *
             * USERS.role은 일반/심판/관리자 권한이고,
             * 클럽장 여부는 clubs_member.role로 판단한다.
             *
             * clubs_member.role
             * 1 = 일반 팀원
             * 2 = 팀장
             */
            ClubDAO clubDao = ClubDAO.getInstance();

            int userNum = vo.getUser_num().intValue();

            int myClubNum = clubDao.getMyActiveClubNum(userNum);
            int clubRole = 0;

            if (myClubNum > 0) {
                clubRole = clubDao.getMyClubRole(userNum);

                session.setAttribute("myClubNum", myClubNum);
                session.setAttribute("clubRole", clubRole);
                session.setAttribute("isClubLeader", clubRole == 2);
            } else {
                session.removeAttribute("myClubNum");
                session.removeAttribute("clubRole");
                session.removeAttribute("isClubLeader");
            }

            /*
             * 비로그인 상태에서 접근했던 페이지가 있으면 로그인 후 원래 페이지로 이동
             * 예: /user/dashboard.do 접근 → 로그인 → /user/dashboard.do 이동
             */
            String returnUrl = (String) session.getAttribute("returnUrl");

            if (returnUrl != null && returnUrl.length() > 0) {
                session.removeAttribute("returnUrl");
                return "redirect:" + returnUrl;
            }
			return "redirect:/main/main.do";

		}


		return "users/login.jsp";
	}

}

