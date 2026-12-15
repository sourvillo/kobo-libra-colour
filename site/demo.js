const control = document.querySelector("#stage");
const image = document.querySelector("#impression");
const caption = document.querySelector("#stage-caption");
const impressions = [
  ["Первые линии", "Тонкий контур станции на берегу"],
  ["Главный мотив", "Проступили крыша станции и фонарь"],
  ["Окружение", "Вокруг станции проявились склон и море"],
  ["Передний план", "На переднем плане появились травы"],
  ["Последние штрихи", "Почти готовый рисунок с штриховкой"],
  ["Цветной оттиск", "Завершённая гравюра с красным фонарём"]
];

function showImpression() {
  const stage = control.valueAsNumber;
  const [label, description] = impressions[stage - 1];
  image.src = "assets/stage-" + stage + ".jpg";
  image.alt = description;
  caption.textContent = stage + " из 6 · " + label;
  control.setAttribute("aria-valuetext", caption.textContent);
}

control.addEventListener("input", showImpression);
showImpression();
control.closest(".controls").hidden = false;
