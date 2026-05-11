package kr.notice.action;

import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

/**
 * 공지사항 관리 (관리자용)
 *
 * URL:  /adm/notice/list.do
 * View: /WEB-INF/views/adm/notice/list.jsp
 *
 * 깡통 단계:
 *   - 더미 데이터 (List<Map>)
 *   - 상태별 통계 (게시중/비공개) 포함
 *   - 검색/페이징 UI만, 실제 동작 X
 *
 * TODO (관리자 도메인 담당자):
 *   - NoticeVO + NoticeDAO 만들기
 *   - 권한 체크 (role=4 ADM 만 진입)
 *   - 검색/페이징 처리
 *   - 작성/수정/삭제 액션 별도 추가
 *      /adm/notice/createForm.do
 *      /adm/notice/create.do
 *      /adm/notice/editForm.do
 *      /adm/notice/edit.do
 *      /adm/notice/delete.do
 *      /adm/notice/toggleStatus.do  (게시중/비공개 토글)
 */
public class AdmNoticeListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 관리자 권한 체크
        // HttpSession session = request.getSession();
        // Integer role = (Integer) session.getAttribute("role");
        // if (role == null || role != 4) {
        //     return "redirect:/com/main.do";
        // }

       NoticeDAO dao = NoticeDAO.getInstance();
       int count = dao.getNoticeCount();
       List<NoticeVO> notices = null;
       if(count > 0) {
    	   notices = dao.getNoticeList(1, count);
       }
       
     

        request.setAttribute("notices",        notices);
        request.setAttribute("totalCount",     count);


        // 페이징 (깡통은 1페이지 고정)
        request.setAttribute("currentPage", 1);
        request.setAttribute("totalPages",  1);

        return "adm/notice/list.jsp";
    }




    private static Date daysFromNow(int days) {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_MONTH, days);
        return cal.getTime();
    }
}