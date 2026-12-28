const books = [
  {
    author: 'John Owen',
    title: 'The Mortification of Sin',
    summary: 'A study of how believers confront persistent sin through the work of the Holy Spirit.',
  },
  {
    author: 'John Bunyan',
    title: 'The Pilgrim’s Progress',
    summary: 'An allegory that follows Christian on his journey from the City of Destruction to the Celestial City.',
  },
  {
    author: 'Jonathan Edwards',
    title: 'Religious Affections',
    summary: 'An examination of genuine faith and how it shapes what we love and how we live.',
  },
  {
    author: 'Thomas Watson',
    title: 'A Body of Divinity',
    summary: 'A tour of Christian doctrine through the questions and answers of the Westminster Shorter Catechism.',
  },
  {
    author: 'Thomas Brooks',
    title: 'Precious Remedies Against Satan’s Devices',
    summary: 'Pastoral counsel on recognizing temptation and responding with Scripture.',
  },
  {
    author: 'E. M. Bounds',
    title: 'Power Through Prayer',
    summary: 'A later classic on the role of prayer in the life and work of a Christian minister.',
  },
  {
    author: 'William Perkins',
    title: 'The Art of Prophesying',
    summary: 'A guide to interpreting Scripture and explaining it clearly in preaching.',
  },
  {
    author: 'Thomas Goodwin',
    title: 'The Heart of Christ',
    summary: 'An exploration of Christ’s continuing compassion for believers.',
  },
  {
    author: 'Richard Baxter',
    title: 'The Reformed Pastor',
    summary: 'Counsel to ministers on personal discipline and caring for the people they serve.',
  },
]

export default function PuritanBookCollection() {
  return (
    <section aria-labelledby="puritan-books-heading" className="bg-white py-14 sm:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <h2 id="puritan-books-heading" className="font-display text-3xl font-bold text-gray-900">
          Puritan Book Collection
        </h2>
        <p className="mt-2 text-gray-600">
          Puritan classics, New England theology, and later writings on prayer.
        </p>
        <ul className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {books.map(({ author, title, summary }) => (
            <li key={author} className="rounded-2xl border border-gray-200 bg-gray-50 p-5">
              <h3 className="font-display text-lg font-semibold text-gray-900">{title}</h3>
              <p className="mt-1 text-sm font-medium text-primary-700">{author}</p>
              <p className="mt-3 text-sm leading-relaxed text-gray-600">{summary}</p>
            </li>
          ))}
        </ul>
      </div>
    </section>
  )
}
