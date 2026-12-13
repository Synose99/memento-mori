# Do zrobienia

Lista otwartych prac. Po zrobieniu przenieś wpis do CHANGELOG.md.

## Teraz
- [ ] Augmenty w stylu areny LoL, które zmieniają działanie i wygląd czarów (osobna sesja Claude, gałąź `augmenty`).
- [ ] Ikony przedmiotów, augmentów, statystyk i czarów obronnych w stylu T/155 (prośba do Codexa „Interfejs”). Zlecenie na 57 ikon przedmiotów: `docs/zlecenia/ikony-przedmiotow.md`. Do tego czasu przedmioty używają pól z atlasów `zasoby/ikony`.
- [ ] Animacje czarów obronnych dla czterech bohaterów (prośba do Codexa „Animator spelli” i „Animator postaci”).
- [ ] Warianty animacji czarów zależne od augmentów (Codex „Animator spelli”, po ustaleniu listy augmentów).

## Potem
- [ ] Kooperacja sieciowa: do 4 graczy, każdy steruje swoim bohaterem (ENet na desktopie, WebRTC w przeglądarce).
- [ ] Wersja przeglądarkowa z tego samego projektu.
- [ ] Potwory z aktywną obroną (wymaga animacji obrony potworów).
- [ ] Więcej rodzajów potworów niż obecna czwórka i bossowie w pokojach 5 i 10.
- [ ] Wersja III animacji postaci (żywsze rytuały) po jej ukończeniu w pracowni: `narzedzia/synchronizuj.py`.
- [ ] Zapis wyprawy w trakcie.

## Znane problemy
- Augmentów jeszcze brak w puli (gałąź `augmenty` w toku), więc po pokojach z augmentem od razu otwiera się kram.
- Czar obronny używa animacji bloku z pracowni, z kolorem postaci. Właściwe animacje są do zrobienia.
- Ruch aktorów w widoku z oddali liczony jest co drugą klatkę, by utrzymać płynność przy ośmiu postaciach.
