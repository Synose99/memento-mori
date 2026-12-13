# Do zrobienia

Lista otwartych prac. Po zrobieniu przenieś wpis do CHANGELOG.md.

## Teraz
- [x] Augmenty w stylu areny LoL, które zmieniają działanie i wygląd czarów (40 augmentów, gałąź `claude/augmenty-7b36a3`).
- [ ] Pełny katalog przedmiotów: pasywne, aktywne, zużywalne, ścieżki składania (osobna sesja Claude, gałąź `przedmioty`).
- [ ] Ikony przedmiotów, augmentów, statystyk i czarów obronnych w stylu T/155 (prośba do Codexa „Interfejs”).
- [ ] Animacje czarów obronnych dla czterech bohaterów (prośba do Codexa „Animator spelli” i „Animator postaci”).
- [ ] Warianty animacji czarów zależne od augmentów (Codex „Animator spelli”, zlecenie: `docs/zlecenia/animator-spelli-augmenty.md`).
- [ ] Ikony 40 augmentów w stylu T/155 (Codex „Interfejs”, zlecenie: `docs/zlecenia/interfejs-ikony-augmentow.md`). Do tego czasu pola z atlasów `dary`, `atrybuty` i bohaterów.
- [ ] Ekran wyboru augmentu: wybór bohatera dla augmentów ogólnych (`dla` = 0) i podświetlenie zmienionych czarów (`czary`).

## Potem
- [ ] Kooperacja sieciowa: do 4 graczy, każdy steruje swoim bohaterem (ENet na desktopie, WebRTC w przeglądarce).
- [ ] Wersja przeglądarkowa z tego samego projektu.
- [ ] Potwory z aktywną obroną (wymaga animacji obrony potworów).
- [ ] Więcej rodzajów potworów niż obecna czwórka i bossowie w pokojach 5 i 10.
- [ ] Wersja III animacji postaci (żywsze rytuały) po jej ukończeniu w pracowni: `narzedzia/synchronizuj.py`.
- [ ] Muzyka i dźwięki interfejsu wg czatu „Dźwięk”.
- [ ] Zapis wyprawy w trakcie.

## Znane problemy
- Czar obronny używa animacji bloku z pracowni, z kolorem postaci. Właściwe animacje są do zrobienia.
- Ruch aktorów w widoku z oddali liczony jest co drugą klatkę, by utrzymać płynność przy ośmiu postaciach.
