import Foundation

struct ChemicalElement: Identifiable, Hashable {
    var id: String { symbol }
    let atomicNumber: Int
    let symbol: String
    let name: String
    let group: Int
    let period: Int
    let family: ElementFamily
}

enum ElementFamily: String, Hashable {
    case nonmetal
    case nobleGas
    case alkaliMetal
    case alkalineEarth
    case metalloid
    case halogen
    case postTransition
    case transitionMetal
    case lanthanide
    case actinide
}

enum PeriodicTableData {
    static let elements: [ChemicalElement] = [
        .init(atomicNumber: 1, symbol: "H", name: "Водород", group: 1, period: 1, family: .nonmetal),
        .init(atomicNumber: 2, symbol: "He", name: "Гелий", group: 18, period: 1, family: .nobleGas),
        .init(atomicNumber: 3, symbol: "Li", name: "Литий", group: 1, period: 2, family: .alkaliMetal),
        .init(atomicNumber: 4, symbol: "Be", name: "Бериллий", group: 2, period: 2, family: .alkalineEarth),
        .init(atomicNumber: 5, symbol: "B", name: "Бор", group: 13, period: 2, family: .metalloid),
        .init(atomicNumber: 6, symbol: "C", name: "Углерод", group: 14, period: 2, family: .nonmetal),
        .init(atomicNumber: 7, symbol: "N", name: "Азот", group: 15, period: 2, family: .nonmetal),
        .init(atomicNumber: 8, symbol: "O", name: "Кислород", group: 16, period: 2, family: .nonmetal),
        .init(atomicNumber: 9, symbol: "F", name: "Фтор", group: 17, period: 2, family: .halogen),
        .init(atomicNumber: 10, symbol: "Ne", name: "Неон", group: 18, period: 2, family: .nobleGas),
        .init(atomicNumber: 11, symbol: "Na", name: "Натрий", group: 1, period: 3, family: .alkaliMetal),
        .init(atomicNumber: 12, symbol: "Mg", name: "Магний", group: 2, period: 3, family: .alkalineEarth),
        .init(atomicNumber: 13, symbol: "Al", name: "Алюминий", group: 13, period: 3, family: .postTransition),
        .init(atomicNumber: 14, symbol: "Si", name: "Кремний", group: 14, period: 3, family: .metalloid),
        .init(atomicNumber: 15, symbol: "P", name: "Фосфор", group: 15, period: 3, family: .nonmetal),
        .init(atomicNumber: 16, symbol: "S", name: "Сера", group: 16, period: 3, family: .nonmetal),
        .init(atomicNumber: 17, symbol: "Cl", name: "Хлор", group: 17, period: 3, family: .halogen),
        .init(atomicNumber: 18, symbol: "Ar", name: "Аргон", group: 18, period: 3, family: .nobleGas),
        .init(atomicNumber: 19, symbol: "K", name: "Калий", group: 1, period: 4, family: .alkaliMetal),
        .init(atomicNumber: 20, symbol: "Ca", name: "Кальций", group: 2, period: 4, family: .alkalineEarth),
        .init(atomicNumber: 21, symbol: "Sc", name: "Скандий", group: 3, period: 4, family: .transitionMetal),
        .init(atomicNumber: 22, symbol: "Ti", name: "Титан", group: 4, period: 4, family: .transitionMetal),
        .init(atomicNumber: 23, symbol: "V", name: "Ванадий", group: 5, period: 4, family: .transitionMetal),
        .init(atomicNumber: 24, symbol: "Cr", name: "Хром", group: 6, period: 4, family: .transitionMetal),
        .init(atomicNumber: 25, symbol: "Mn", name: "Марганец", group: 7, period: 4, family: .transitionMetal),
        .init(atomicNumber: 26, symbol: "Fe", name: "Железо", group: 8, period: 4, family: .transitionMetal),
        .init(atomicNumber: 27, symbol: "Co", name: "Кобальт", group: 9, period: 4, family: .transitionMetal),
        .init(atomicNumber: 28, symbol: "Ni", name: "Никель", group: 10, period: 4, family: .transitionMetal),
        .init(atomicNumber: 29, symbol: "Cu", name: "Медь", group: 11, period: 4, family: .transitionMetal),
        .init(atomicNumber: 30, symbol: "Zn", name: "Цинк", group: 12, period: 4, family: .transitionMetal),
        .init(atomicNumber: 31, symbol: "Ga", name: "Галлий", group: 13, period: 4, family: .postTransition),
        .init(atomicNumber: 32, symbol: "Ge", name: "Германий", group: 14, period: 4, family: .metalloid),
        .init(atomicNumber: 33, symbol: "As", name: "Мышьяк", group: 15, period: 4, family: .metalloid),
        .init(atomicNumber: 34, symbol: "Se", name: "Селен", group: 16, period: 4, family: .nonmetal),
        .init(atomicNumber: 35, symbol: "Br", name: "Бром", group: 17, period: 4, family: .halogen),
        .init(atomicNumber: 36, symbol: "Kr", name: "Криптон", group: 18, period: 4, family: .nobleGas),
        .init(atomicNumber: 37, symbol: "Rb", name: "Рубидий", group: 1, period: 5, family: .alkaliMetal),
        .init(atomicNumber: 38, symbol: "Sr", name: "Стронций", group: 2, period: 5, family: .alkalineEarth),
        .init(atomicNumber: 39, symbol: "Y", name: "Иттрий", group: 3, period: 5, family: .transitionMetal),
        .init(atomicNumber: 40, symbol: "Zr", name: "Цирконий", group: 4, period: 5, family: .transitionMetal),
        .init(atomicNumber: 41, symbol: "Nb", name: "Ниобий", group: 5, period: 5, family: .transitionMetal),
        .init(atomicNumber: 42, symbol: "Mo", name: "Молибден", group: 6, period: 5, family: .transitionMetal),
        .init(atomicNumber: 43, symbol: "Tc", name: "Технеций", group: 7, period: 5, family: .transitionMetal),
        .init(atomicNumber: 44, symbol: "Ru", name: "Рутений", group: 8, period: 5, family: .transitionMetal),
        .init(atomicNumber: 45, symbol: "Rh", name: "Родий", group: 9, period: 5, family: .transitionMetal),
        .init(atomicNumber: 46, symbol: "Pd", name: "Палладий", group: 10, period: 5, family: .transitionMetal),
        .init(atomicNumber: 47, symbol: "Ag", name: "Серебро", group: 11, period: 5, family: .transitionMetal),
        .init(atomicNumber: 48, symbol: "Cd", name: "Кадмий", group: 12, period: 5, family: .transitionMetal),
        .init(atomicNumber: 49, symbol: "In", name: "Индий", group: 13, period: 5, family: .postTransition),
        .init(atomicNumber: 50, symbol: "Sn", name: "Олово", group: 14, period: 5, family: .postTransition),
        .init(atomicNumber: 51, symbol: "Sb", name: "Сурьма", group: 15, period: 5, family: .metalloid),
        .init(atomicNumber: 52, symbol: "Te", name: "Теллур", group: 16, period: 5, family: .metalloid),
        .init(atomicNumber: 53, symbol: "I", name: "Иод", group: 17, period: 5, family: .halogen),
        .init(atomicNumber: 54, symbol: "Xe", name: "Ксенон", group: 18, period: 5, family: .nobleGas),
        .init(atomicNumber: 55, symbol: "Cs", name: "Цезий", group: 1, period: 6, family: .alkaliMetal),
        .init(atomicNumber: 56, symbol: "Ba", name: "Барий", group: 2, period: 6, family: .alkalineEarth),
        .init(atomicNumber: 57, symbol: "La", name: "Лантан", group: 3, period: 6, family: .lanthanide),
        .init(atomicNumber: 72, symbol: "Hf", name: "Гафний", group: 4, period: 6, family: .transitionMetal),
        .init(atomicNumber: 73, symbol: "Ta", name: "Тантал", group: 5, period: 6, family: .transitionMetal),
        .init(atomicNumber: 74, symbol: "W", name: "Вольфрам", group: 6, period: 6, family: .transitionMetal),
        .init(atomicNumber: 75, symbol: "Re", name: "Рений", group: 7, period: 6, family: .transitionMetal),
        .init(atomicNumber: 76, symbol: "Os", name: "Осмий", group: 8, period: 6, family: .transitionMetal),
        .init(atomicNumber: 77, symbol: "Ir", name: "Иридий", group: 9, period: 6, family: .transitionMetal),
        .init(atomicNumber: 78, symbol: "Pt", name: "Платина", group: 10, period: 6, family: .transitionMetal),
        .init(atomicNumber: 79, symbol: "Au", name: "Золото", group: 11, period: 6, family: .transitionMetal),
        .init(atomicNumber: 80, symbol: "Hg", name: "Ртуть", group: 12, period: 6, family: .transitionMetal),
        .init(atomicNumber: 81, symbol: "Tl", name: "Таллий", group: 13, period: 6, family: .postTransition),
        .init(atomicNumber: 82, symbol: "Pb", name: "Свинец", group: 14, period: 6, family: .postTransition),
        .init(atomicNumber: 83, symbol: "Bi", name: "Висмут", group: 15, period: 6, family: .postTransition),
        .init(atomicNumber: 84, symbol: "Po", name: "Полоний", group: 16, period: 6, family: .postTransition),
        .init(atomicNumber: 85, symbol: "At", name: "Астат", group: 17, period: 6, family: .halogen),
        .init(atomicNumber: 86, symbol: "Rn", name: "Радон", group: 18, period: 6, family: .nobleGas),
        .init(atomicNumber: 87, symbol: "Fr", name: "Франций", group: 1, period: 7, family: .alkaliMetal),
        .init(atomicNumber: 88, symbol: "Ra", name: "Радий", group: 2, period: 7, family: .alkalineEarth),
        .init(atomicNumber: 89, symbol: "Ac", name: "Актиний", group: 3, period: 7, family: .actinide),
        .init(atomicNumber: 104, symbol: "Rf", name: "Резерфордий", group: 4, period: 7, family: .transitionMetal),
        .init(atomicNumber: 105, symbol: "Db", name: "Дубний", group: 5, period: 7, family: .transitionMetal),
        .init(atomicNumber: 106, symbol: "Sg", name: "Сиборгий", group: 6, period: 7, family: .transitionMetal),
        .init(atomicNumber: 107, symbol: "Bh", name: "Борий", group: 7, period: 7, family: .transitionMetal),
        .init(atomicNumber: 108, symbol: "Hs", name: "Хассий", group: 8, period: 7, family: .transitionMetal),
        .init(atomicNumber: 109, symbol: "Mt", name: "Мейтнерий", group: 9, period: 7, family: .transitionMetal),
        .init(atomicNumber: 110, symbol: "Ds", name: "Дармштадтий", group: 10, period: 7, family: .transitionMetal),
        .init(atomicNumber: 111, symbol: "Rg", name: "Рентгений", group: 11, period: 7, family: .transitionMetal),
        .init(atomicNumber: 112, symbol: "Cn", name: "Коперниций", group: 12, period: 7, family: .transitionMetal),
        .init(atomicNumber: 113, symbol: "Nh", name: "Нихоний", group: 13, period: 7, family: .postTransition),
        .init(atomicNumber: 114, symbol: "Fl", name: "Флеровий", group: 14, period: 7, family: .postTransition),
        .init(atomicNumber: 115, symbol: "Mc", name: "Московий", group: 15, period: 7, family: .postTransition),
        .init(atomicNumber: 116, symbol: "Lv", name: "Ливерморий", group: 16, period: 7, family: .postTransition),
        .init(atomicNumber: 117, symbol: "Ts", name: "Теннессин", group: 17, period: 7, family: .halogen),
        .init(atomicNumber: 118, symbol: "Og", name: "Оганесон", group: 18, period: 7, family: .nobleGas),
        .init(atomicNumber: 58, symbol: "Ce", name: "Церий", group: 4, period: 8, family: .lanthanide),
        .init(atomicNumber: 59, symbol: "Pr", name: "Празеодим", group: 5, period: 8, family: .lanthanide),
        .init(atomicNumber: 60, symbol: "Nd", name: "Неодим", group: 6, period: 8, family: .lanthanide),
        .init(atomicNumber: 61, symbol: "Pm", name: "Прометий", group: 7, period: 8, family: .lanthanide),
        .init(atomicNumber: 62, symbol: "Sm", name: "Самарий", group: 8, period: 8, family: .lanthanide),
        .init(atomicNumber: 63, symbol: "Eu", name: "Европий", group: 9, period: 8, family: .lanthanide),
        .init(atomicNumber: 64, symbol: "Gd", name: "Гадолиний", group: 10, period: 8, family: .lanthanide),
        .init(atomicNumber: 65, symbol: "Tb", name: "Тербий", group: 11, period: 8, family: .lanthanide),
        .init(atomicNumber: 66, symbol: "Dy", name: "Диспрозий", group: 12, period: 8, family: .lanthanide),
        .init(atomicNumber: 67, symbol: "Ho", name: "Гольмий", group: 13, period: 8, family: .lanthanide),
        .init(atomicNumber: 68, symbol: "Er", name: "Эрбий", group: 14, period: 8, family: .lanthanide),
        .init(atomicNumber: 69, symbol: "Tm", name: "Тулий", group: 15, period: 8, family: .lanthanide),
        .init(atomicNumber: 70, symbol: "Yb", name: "Иттербий", group: 16, period: 8, family: .lanthanide),
        .init(atomicNumber: 71, symbol: "Lu", name: "Лютеций", group: 17, period: 8, family: .lanthanide),
        .init(atomicNumber: 90, symbol: "Th", name: "Торий", group: 4, period: 9, family: .actinide),
        .init(atomicNumber: 91, symbol: "Pa", name: "Протактиний", group: 5, period: 9, family: .actinide),
        .init(atomicNumber: 92, symbol: "U", name: "Уран", group: 6, period: 9, family: .actinide),
        .init(atomicNumber: 93, symbol: "Np", name: "Нептуний", group: 7, period: 9, family: .actinide),
        .init(atomicNumber: 94, symbol: "Pu", name: "Плутоний", group: 8, period: 9, family: .actinide),
        .init(atomicNumber: 95, symbol: "Am", name: "Америций", group: 9, period: 9, family: .actinide),
        .init(atomicNumber: 96, symbol: "Cm", name: "Кюрий", group: 10, period: 9, family: .actinide),
        .init(atomicNumber: 97, symbol: "Bk", name: "Берклий", group: 11, period: 9, family: .actinide),
        .init(atomicNumber: 98, symbol: "Cf", name: "Калифорний", group: 12, period: 9, family: .actinide),
        .init(atomicNumber: 99, symbol: "Es", name: "Эйнштейний", group: 13, period: 9, family: .actinide),
        .init(atomicNumber: 100, symbol: "Fm", name: "Фермий", group: 14, period: 9, family: .actinide),
        .init(atomicNumber: 101, symbol: "Md", name: "Менделевий", group: 15, period: 9, family: .actinide),
        .init(atomicNumber: 102, symbol: "No", name: "Нобелий", group: 16, period: 9, family: .actinide),
        .init(atomicNumber: 103, symbol: "Lr", name: "Лоуренсий", group: 17, period: 9, family: .actinide)
    ]

    static let elementByPosition: [String: ChemicalElement] = Dictionary(
        uniqueKeysWithValues: elements.map { ("\($0.period)-\($0.group)", $0) }
    )
}
