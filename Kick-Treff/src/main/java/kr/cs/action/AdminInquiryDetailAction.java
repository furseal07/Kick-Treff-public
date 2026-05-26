package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminInquiryDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

    	 HttpSession session = request.getSession(false);
         UsersVO loginUser = null;

         if (session != null && session.getAttribute("loginUser") instanceof UsersVO) {
             loginUser = (UsersVO) session.getAttribute("loginUser");
         }

         if (loginUser == null) {
             return AuthUtil.loginRequired(request);
         }

         if (loginUser.getRole() != 9) {
             request.setAttribute("alertMsg", "관리자만 접근할 수 있습니다.");
             request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
             return "common/alert.jsp";
         }

    	
    	
    	
        int inquiry_num = Integer.parseInt(request.getParameter("inquiry_num"));
        
        InquiryDAO dao = InquiryDAO.getInstance();
        InquiryVO list = new InquiryVO();
        InquiryVO inquiry = dao.getInquiry(inquiry_num);

        request.setAttribute("inquiry", inquiry); 
       
        return "inquiry/adminInquiryDetail.jsp";
    }
}