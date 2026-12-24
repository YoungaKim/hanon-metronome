# 하농 메트로놈

하농(Hanon, *The Virtuoso Pianist*) 연습용 메트로놈 웹 페이지입니다.
<https://youngakim.github.io/hanon-metronome/>

## 기능

- **메트로놈:** 30~240 BPM. 4분음표마다 한 번 울리고, 박자는 번호에 맞춰 자동으로 바뀝니다.
- **반복 연습:** 같은 번호를 정한 횟수만큼 치며 칠 때마다 템포를 올립니다. 다음 번호로 넘어가면 처음 템포로 돌아갑니다. 순서는 1~31번, 39번, 41번, 42번입니다.
- **듣기:** 마이크로 연주를 듣고 속도, 고르기 점수, 흔들림을 보여 줍니다. 1~31번은 치는 소리로 번호를 알아냅니다.
- **자동 기록:** 저장 버튼 없이 연습이 기록됩니다. 마이크가 켜져 있는데 연주가 안 들리면 기록하지 않습니다.
- **악보:** 1~60번 전체와 다음 번호 미리 보기가 있습니다.
- **녹음:** 휴대폰 화면에서만 됩니다. 녹음은 그 기기에만 저장됩니다.

## 기록 저장

기록은 기기의 브라우저에 저장됩니다. 기기를 연결 링크로 이으면 Supabase를 거쳐 자동으로 맞춰집니다.
연결 링크는 비밀번호와 같으니 다른 사람에게 주지 마세요. 서버 쪽 정의는 `supabase/hanon_sync.sql`에 있습니다.

## 악보 출처

`scores/`의 1~20번 악보는 [Mutopia Project](https://www.mutopiaproject.org/)의 LilyPond 원본
(Schirmer 1900년판, Steve Taylor·Javier Ruiz-Alma 편집)을 LilyPond로 다시 그린 것으로,
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) 라이선스를 따릅니다.

21~60번 악보는 G. Schirmer 1900년판 스캔(퍼블릭 도메인)입니다.
