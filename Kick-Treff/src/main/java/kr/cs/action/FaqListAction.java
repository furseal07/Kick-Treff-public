package kr.cs.action;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

public class FaqListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        List<Map<String, String>> faqList = new ArrayList<>();

        addFaq(faqList, "회원가입은 누구나 할 수 있나요?",
                "일반 사용자는 회원가입 후 팀 찾기, 매치 조회, 커뮤니티, 랭킹, 마이페이지 기능을 이용할 수 있습니다. 심판 계정은 관리자가 별도로 생성합니다.");

        addFaq(faqList, "한 명이 여러 팀에 가입할 수 있나요?",
                "현재 KICK-TREFF는 1인 1팀 소속을 기준으로 운영합니다. 이미 소속팀이 있는 경우 다른 팀 가입 신청이나 팀 생성이 제한됩니다.");

        addFaq(faqList, "팀은 어떻게 생성하나요?",
                "로그인 후 클럽 메뉴에서 팀 생성을 진행할 수 있습니다. 팀을 생성한 회원은 해당 팀의 팀장이 됩니다.");

        addFaq(faqList, "매치 신청은 누가 할 수 있나요?",
                "매치 신청은 팀장 권한을 가진 회원이 할 수 있습니다. 일반 팀원은 매치를 조회할 수 있지만 팀 단위 신청은 팀장이 진행합니다.");

        addFaq(faqList, "경기 기록은 누가 입력하나요?",
                "경기 결과와 선수 기록은 심판 계정이 입력합니다. 심판이 스코어, 득점자, 어시스트, 경고, 퇴장을 등록하면 경기 상태가 완료 처리됩니다.");

        addFaq(faqList, "MOM 투표와 매너 투표는 언제 할 수 있나요?",
                "매치가 완료된 후 경기 참여자는 MOM 투표와 매너 투표를 진행할 수 있습니다.");

        addFaq(faqList, "비밀번호를 잊어버렸어요.",
                "로그인 화면의 아이디/비밀번호 찾기 메뉴에서 본인 확인 정보를 입력한 뒤 비밀번호를 재설정할 수 있습니다.");

        addFaq(faqList, "부적절한 게시글이나 댓글은 어떻게 신고하나요?",
                "게시글 또는 댓글 상세 화면의 신고 버튼을 통해 신고할 수 있습니다. 접수된 신고는 관리자가 확인 후 처리합니다.");

        addFaq(faqList, "포인트 충전은 실제 결제인가요?",
                "현재 프로젝트의 포인트 기능은 시연용 가상 머니 기능입니다. 실제 결제나 환급은 발생하지 않습니다.");

        addFaq(faqList, "문의 답변은 어디서 확인하나요?",
                "로그인 후 고객센터의 내 문의내역에서 문의 상태와 관리자 답변을 확인할 수 있습니다.");

        request.setAttribute("faqList", faqList);

        return "cs/faq.jsp";
    }

    private void addFaq(List<Map<String, String>> list, String question, String answer) {
        Map<String, String> faq = new HashMap<>();
        faq.put("question", question);
        faq.put("answer", answer);
        list.add(faq);
    }
}