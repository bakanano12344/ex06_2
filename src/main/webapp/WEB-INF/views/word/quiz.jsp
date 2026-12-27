<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>단어 퀴즈</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<style>
    body { background-color: #f8f9fa; padding-bottom: 100px; }
    .quiz-card { background: white; border-radius: 15px; padding: 20px; margin-bottom: 20px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
    .option-label { display: block; padding: 10px 15px; border: 2px solid #e9ecef; border-radius: 10px; margin-bottom: 8px; cursor: pointer; transition: 0.2s; }
    .option-label:hover { background-color: #f1f3f5; }
    /* 라디오 버튼 숨기고 디자인 커스텀 */
    input[type="radio"] { display: none; }
    input[type="radio"]:checked + .option-label { border-color: #0d6efd; background-color: #e7f1ff; color: #0d6efd; font-weight: bold; }
    
    /* 정답/오답 표시용 스타일 */
    .correct-answer { border-color: #198754 !important; background-color: #d1e7dd !important; color: #0f5132 !important; }
    .wrong-answer { border-color: #dc3545 !important; background-color: #f8d7da !important; color: #842029 !important; }
</style>
</head>
<body>

<div class="container mt-5" style="max-width: 600px;">
    <h2 class="text-center fw-bold mb-4">📝 Day ${day} 퀴즈</h2>

    <form id="quizForm">
        <c:forEach items="${quizList}" var="q" varStatus="status">
            <div class="quiz-card">
                <h4 class="fw-bold mb-3">Q${status.count}. <c:out value="${q.word.wordSpell}"/></h4>
                

                <c:forEach items="${q.options}" var="opt" varStatus="option">
                    <div>
                        <input type="radio" name="q_${status.index}" id="opt_${status.index}_${option.index}" value="${option.index}">
                        <label class="option-label" for="opt_${status.index}_${option.index}">
                            <c:out value="${opt}"/>
                        </label>
                    </div>
                </c:forEach>
            </div>
        </c:forEach>

        <p id="notice" role="status"></p>
        <c:if test="${empty quizList}"><p>등록된 문제가 없습니다. <a href="/">홈으로</a></p></c:if>
        <c:if test="${not empty quizList}"><button id="grade" type="button" class="btn btn-primary btn-lg w-100" onclick="gradeQuiz()">채점하기</button></c:if>
    </form>
    
    <div class="modal fade" id="resultModal" tabindex="-1">
      <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
          <div class="modal-header">
            <h5 class="modal-title">퀴즈 결과</h5>
            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
          </div>
          <div class="modal-body text-center">
            <h1 class="display-4 fw-bold" id="scoreText">0점</h1>
            <p id="resultMessage"></p>
          </div>
          <div class="modal-footer">
            <a href="/" class="btn btn-secondary">메인으로</a>
            <button type="button" class="btn btn-primary" data-bs-dismiss="modal">오답 확인하기</button>
          </div>
        </div>
      </div>
    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    async function gradeQuiz() {
        const cards = Array.from(document.querySelectorAll('.quiz-card'));
        const choices = cards.map(card => card.querySelector('input:checked'));
        const notice = document.getElementById('notice');
        const button = document.getElementById('grade');
        if (!cards.length || choices.includes(null)) {
            notice.textContent = '모든 문항에 답을 선택해 주세요.';
            return;
        }
        const body = new URLSearchParams({attemptId: '${attemptId}'});
        choices.forEach(choice => body.append('answers', choice.value));
        const radios = document.querySelectorAll('#quizForm input');
        radios.forEach(input => input.disabled = true);
        button.disabled = true;
        notice.textContent = '채점 중입니다.';
        try {
            const response = await fetch('<c:url value="/word/saveScore"/>', {
                method: 'POST', body, headers: {'X-CSRF-TOKEN': '${_csrf.token}'}
            });
            if (!response.ok || response.redirected) throw new Error();
            const keys = await response.json();
            let correct = 0;
            cards.forEach((card, i) => {
                const answer = card.querySelectorAll('input')[keys[i]];
                answer.nextElementSibling.classList.add('correct-answer');
                if (answer === choices[i]) correct++;
                else choices[i].nextElementSibling.classList.add('wrong-answer');
            });
            document.getElementById('scoreText').textContent = Math.round(100 * correct / cards.length) + '점';
            document.getElementById('resultMessage').textContent = cards.length + '문제 중 ' + correct + '개 맞췄어요!';
            notice.textContent = '채점 완료 · 일차별 최고 점수가 기록됩니다.';
            new bootstrap.Modal(document.getElementById('resultModal')).show();
        } catch (error) {
            notice.textContent = '결과를 확인할 수 없습니다. 로그인과 연결 상태를 확인하고 퀴즈를 다시 열어 주세요.';
            button.disabled = false;
            radios.forEach(input => input.disabled = false);
        }
    }
</script>
</body>
</html>
