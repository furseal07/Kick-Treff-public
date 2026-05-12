package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;

public class AdminInquiryDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        int inquiry_num = Integer.parseInt(request.getParameter("inquiry_num"));
        
        InquiryDAO dao = InquiryDAO.getInstance();
        InquiryVO list = new InquiryVO();
        InquiryVO inquiry = dao.getInquiry(inquiry_num);

        request.setAttribute("inquiry", inquiry); 
       
        return "inquiry/adminInquiryDetail.jsp";
    }
}